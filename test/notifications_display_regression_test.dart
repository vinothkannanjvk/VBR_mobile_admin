import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/core/services/ad_service.dart';
import 'package:vbr/core/services/api_service.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/core/widgets/app_banner_ad_widget.dart';
import 'package:vbr/core/widgets/background_scaffold.dart';
import 'package:vbr/data/providers/app_provider.dart';
import 'package:vbr/data/repositories/app_repository.dart';
import 'package:vbr/modules/notifications/controllers/notifications_controller.dart';
import 'package:vbr/modules/notifications/views/notifications_view.dart';
import 'package:vbr/modules/side_menu/controllers/side_menu_controller.dart';

class _MockNotificationsApiService implements IApiService {
  List<Map<String, dynamic>> payload;
  bool shouldFailNext = false;

  _MockNotificationsApiService(this.payload);

  @override
  Future<Response> getRequest(String endpoint, {Map<String, dynamic>? query}) async {
    if (shouldFailNext) {
      shouldFailNext = false;
      return const Response(statusCode: 500, body: {'message': 'Transient error'});
    }
    if (endpoint == '/notifications') {
      return Response(statusCode: 200, body: List<Map<String, dynamic>>.from(payload));
    }
    return const Response(statusCode: 200, body: []);
  }

  @override
  Future<Response> postRequest(String endpoint, dynamic data) async {
    return const Response(statusCode: 200, body: {'success': true});
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.reset();
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets(
    'NotificationsView bottomNavigationBar shrink-wraps banner ad and keeps notifications visible',
    (tester) async {
      final api = _MockNotificationsApiService([
        {
          'id': 'n-1',
          'title': "Today's 4D Prediction",
          'message': 'Today focus number is 9087.',
          'audience': 'All Countries',
          'sentAt': '05 Dec 2026, 06:17 pm',
        },
        {
          'id': 'n-2',
          'title': 'New VIP Numbers Available',
          'message': 'Malaysia VIP numbers updated.',
          'audience': 'Malaysia',
          'sentAt': '05 Dec 2026, 05:30 pm',
        },
      ]);

      Get.put<IAdService>(AdService());
      final session = Get.put<SessionService>(SessionService()..updateSelectedCountry('malaysia'));
      final repo = AppRepository(provider: AppProvider(apiService: api));
      Get.put<AppRepository>(repo);
      Get.put<SideMenuController>(SideMenuController(repository: repo));

      final ctrl = NotificationsController(repository: repo, sessionService: session);
      Get.put<NotificationsController>(ctrl);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: NotificationsView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("Today's 4D Prediction"), findsOneWidget);
      expect(find.text('New VIP Numbers Available'), findsOneWidget);

      // Verify BackgroundScaffold wraps AppBannerAdWidget in a shrink-wrapped Column
      final scaffold = tester.widget<BackgroundScaffold>(find.byType(BackgroundScaffold));
      expect(scaffold.showBottomBannerAd, isFalse);
      expect(scaffold.bottomNavigationBar, isNotNull);
      expect(find.byType(AppBannerAdWidget), findsOneWidget);

      final listBox = tester.renderObject<RenderBox>(find.byType(ListView));
      expect(listBox.size.height, greaterThan(300));

      // Verify a Column(mainAxisSize: MainAxisSize.min) prevents bottomNavigationBar
      // from crushing body height even when its child uses alignment: Alignment.center.
      final bodyKey = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    alignment: Alignment.center,
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('ADVERTISEMENT'),
                        SizedBox(height: 50, width: 320),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            body: SizedBox.expand(key: bodyKey),
          ),
        ),
      );
      await tester.pump();
      final bodyBox = bodyKey.currentContext!.findRenderObject() as RenderBox;
      expect(bodyBox.size.height, greaterThan(450));
    },
  );

  testWidgets('Notifications remain visible after refresh and silent background errors', (tester) async {
    final api = _MockNotificationsApiService([
      {
        'id': 'n-1',
        'title': 'Initial Alert',
        'message': 'First notification',
        'audience': 'All Countries',
        'sentAt': '05 Dec 2026, 05:00 pm',
      },
    ]);

    Get.put<IAdService>(AdService());
    final session = Get.put<SessionService>(SessionService()..updateSelectedCountry('malaysia'));
    final repo = AppRepository(provider: AppProvider(apiService: api));
    Get.put<AppRepository>(repo);
    Get.put<SideMenuController>(SideMenuController(repository: repo));

    final ctrl = NotificationsController(repository: repo, sessionService: session);
    Get.put<NotificationsController>(ctrl);

    await tester.pumpWidget(
      const GetMaterialApp(
        home: NotificationsView(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Initial Alert'), findsOneWidget);

    // Silent failure should NOT wipe visible notifications
    api.shouldFailNext = true;
    await ctrl.refreshNotifications();
    await tester.pumpAndSettle();
    expect(find.text('Initial Alert'), findsOneWidget);

    // Admin sends a new notification -> silent refresh displays both
    api.payload.insert(0, {
      'id': 'n-2',
      'title': 'Newly Sent Admin Alert',
      'message': 'Fresh notification from Send Now',
      'audience': 'All Countries',
      'sentAt': '05 Dec 2026, 06:30 pm',
    });
    await ctrl.refreshNotifications();
    await tester.pumpAndSettle();
    expect(find.text('Newly Sent Admin Alert'), findsOneWidget);
    expect(find.text('Initial Alert'), findsOneWidget);
  });
}
