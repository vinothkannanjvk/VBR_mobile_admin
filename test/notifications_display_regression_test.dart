import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/core/services/ad_service.dart';
import 'package:vbr/core/services/api_service.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/core/services/session_storage.dart';
import 'package:vbr/core/widgets/app_banner_ad_widget.dart';
import 'package:vbr/core/widgets/background_scaffold.dart';
import 'package:vbr/data/models/auth_model.dart';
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

  testWidgets('Clicking a notification removes NEW badge and persists read state across refresh and restart', (tester) async {
    final persistentStorage = MemorySessionStorage();
    final api = _MockNotificationsApiService([
      {
        'id': 'notif-a',
        'title': 'First Admin Push',
        'message': 'Check prediction A',
        'audience': 'All Countries',
        'sentAt': '19 Dec 2026, 10:00 am',
      },
      {
        'id': 'notif-b',
        'title': 'Second Admin Push',
        'message': 'Check prediction B',
        'audience': 'All Countries',
        'sentAt': '19 Dec 2026, 10:05 am',
      },
    ]);

    Get.put<IAdService>(AdService());
    final session1 = SessionService(storage: persistentStorage);
    session1.updateSelectedCountry('malaysia');
    Get.put<SessionService>(session1);
    final repo = AppRepository(provider: AppProvider(apiService: api));
    Get.put<AppRepository>(repo);
    Get.put<SideMenuController>(SideMenuController(repository: repo));

    final ctrl1 = NotificationsController(repository: repo, sessionService: session1);
    Get.put<NotificationsController>(ctrl1);

    await tester.pumpWidget(const GetMaterialApp(home: NotificationsView()));
    await tester.pumpAndSettle();

    expect(find.text('2 new'), findsOneWidget);
    expect(find.text('NEW'), findsNWidgets(2));

    // Tap first notification -> NEW immediately removed, 1 unread remains
    await tester.tap(find.text('First Admin Push'));
    await tester.pumpAndSettle();

    expect(find.text('1 new'), findsOneWidget);
    expect(find.text('NEW'), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);
    expect(find.text('Unread'), findsOneWidget);

    // Refreshing from backend (which omits isRead) preserves read state
    await ctrl1.refreshNotifications();
    await tester.pumpAndSettle();
    expect(find.text('1 new'), findsOneWidget);
    expect(find.text('NEW'), findsOneWidget);

    // Simulate app restart with fresh SessionService & NotificationsController reading same storage
    Get.reset();
    Get.testMode = true;
    Get.put<IAdService>(AdService());
    final session2 = SessionService(storage: persistentStorage);
    await session2.restoreSession();
    Get.put<SessionService>(session2);
    Get.put<AppRepository>(repo);
    Get.put<SideMenuController>(SideMenuController(repository: repo));

    final ctrl2 = NotificationsController(repository: repo, sessionService: session2);
    Get.put<NotificationsController>(ctrl2);

    await tester.pumpWidget(const GetMaterialApp(home: NotificationsView()));
    await tester.pumpAndSettle();

    expect(find.text('1 new'), findsOneWidget);
    expect(find.text('NEW'), findsOneWidget);
    expect(ctrl2.notifications.firstWhere((n) => n.id == 'notif-a').isRead, isTrue);
    expect(ctrl2.notifications.firstWhere((n) => n.id == 'notif-b').isRead, isFalse);
  });

  testWidgets('Notification timestamps convert to selected country timezone and persist across refresh and restart', (tester) async {
    final persistentStorage = MemorySessionStorage();
    final api = _MockNotificationsApiService([
      {
        'id': 'tz-1',
        'title': 'Midnight Rollover Alert',
        'message': 'Testing UTC rollover conversion',
        'audience': 'All Countries',
        // 18:45 UTC on 18 Dec 2026:
        // India (UTC+5:30)  => 19 Dec 2026, 12:15 AM IST
        // Malaysia (UTC+8)  => 19 Dec 2026, 02:45 AM MYT
        // Singapore (UTC+8) => 19 Dec 2026, 02:45 AM SGT
        'sentAt': '18 Dec 2026, 06:45 pm',
        'createdAt': '2026-12-18T18:45:12.000Z',
        'time': '18 Dec 2026, 06:45 pm',
      },
      {
        'id': 'tz-2',
        'title': 'Daytime SentAt Fallback Alert',
        'message': 'Only sentAt provided in UTC',
        'audience': 'All Countries',
        // 06:09 UTC on 19 Dec 2026:
        // India (UTC+5:30)  => 19 Dec 2026, 11:39 AM IST
        // Malaysia (UTC+8)  => 19 Dec 2026, 02:09 PM MYT
        // Singapore (UTC+8) => 19 Dec 2026, 02:09 PM SGT
        'sentAt': '19 Dec 2026, 06:09 am',
        'time': '19 Dec 2026, 06:09 am',
      },
    ]);

    Future<void> pumpForCountry(String country, {String tag = 'initial'}) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      Get.reset();
      Get.testMode = true;
      Get.put<IAdService>(AdService());
      final session = SessionService(storage: persistentStorage)..updateSelectedCountry(country);
      Get.put<SessionService>(session);
      final repo = AppRepository(provider: AppProvider(apiService: api));
      Get.put<AppRepository>(repo);
      Get.put<SideMenuController>(SideMenuController(repository: repo));
      final ctrl = NotificationsController(repository: repo, sessionService: session);
      Get.put<NotificationsController>(ctrl);

      await tester.pumpWidget(
        GetMaterialApp(
          key: ValueKey('$country-$tag'),
          home: const NotificationsView(),
        ),
      );
      await tester.pumpAndSettle();
    }

    // 1. India (IST UTC+5:30)
    await pumpForCountry('india');
    expect(find.text('19 Dec 2026 • 12:15 AM IST'), findsOneWidget);
    expect(find.text('19 Dec 2026 • 11:39 AM IST'), findsOneWidget);

    // Clicking or refreshing must keep exact received time, not current time
    await tester.tap(find.text('Midnight Rollover Alert'));
    await tester.pumpAndSettle();
    await Get.find<NotificationsController>().refreshNotifications();
    await tester.pumpAndSettle();
    expect(find.text('19 Dec 2026 • 12:15 AM IST'), findsOneWidget);

    // 2. Malaysia (MYT UTC+8:00)
    await pumpForCountry('malaysia');
    expect(find.text('19 Dec 2026 • 02:45 AM MYT'), findsOneWidget);
    expect(find.text('19 Dec 2026 • 02:09 PM MYT'), findsOneWidget);

    // 3. Singapore (SGT UTC+8:00) + simulated restart restoring selectedCountry
    await pumpForCountry('singapore');
    await Get.find<SessionService>().saveSession(
      user: const UserModel(id: 'u1', name: 'Tester', email: 't@vbr.com', phone: '123456'),
      country: 'singapore',
      token: 'tok-1',
    );
    expect(find.text('19 Dec 2026 • 02:45 AM SGT'), findsOneWidget);
    expect(find.text('19 Dec 2026 • 02:09 PM SGT'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    Get.reset();
    Get.testMode = true;
    Get.put<IAdService>(AdService());
    final restartedSession = SessionService(storage: persistentStorage);
    await restartedSession.restoreSession();
    expect(restartedSession.selectedCountry.value, 'singapore');
    Get.put<SessionService>(restartedSession);
    final repo = AppRepository(provider: AppProvider(apiService: api));
    Get.put<AppRepository>(repo);
    Get.put<SideMenuController>(SideMenuController(repository: repo));
    Get.put<NotificationsController>(
      NotificationsController(repository: repo, sessionService: restartedSession),
    );
    await tester.pumpWidget(
      const GetMaterialApp(
        key: ValueKey('singapore-restarted'),
        home: NotificationsView(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('19 Dec 2026 • 02:45 AM SGT'), findsOneWidget);
    expect(find.text('19 Dec 2026 • 02:09 PM SGT'), findsOneWidget);
  });
}
