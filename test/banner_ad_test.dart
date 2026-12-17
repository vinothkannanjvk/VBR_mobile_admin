import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:vbr/app/theme/app_theme.dart';
import 'package:vbr/core/services/ad_service.dart';
import 'package:vbr/core/services/network_connectivity_service.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/core/widgets/app_banner_ad_widget.dart';
import 'package:vbr/core/widgets/background_scaffold.dart';
import 'package:vbr/data/providers/app_provider.dart';
import 'package:vbr/data/providers/prediction_provider.dart';
import 'package:vbr/data/providers/results_provider.dart';
import 'package:vbr/data/repositories/app_repository.dart';
import 'package:vbr/data/repositories/prediction_repository.dart';
import 'package:vbr/data/repositories/results_repository.dart';
import 'package:vbr/modules/about_us/controllers/about_us_controller.dart';
import 'package:vbr/modules/about_us/views/about_us_view.dart';
import 'package:vbr/modules/country_home/controllers/country_home_controller.dart';
import 'package:vbr/modules/country_home/views/country_home_view.dart';
import 'package:vbr/modules/india_home/controllers/india_home_controller.dart';
import 'package:vbr/modules/india_home/views/india_home_view.dart';
import 'package:vbr/modules/kerala_guessing/controllers/kerala_guessing_controller.dart';
import 'package:vbr/modules/kerala_guessing/views/kerala_guessing_view.dart';
import 'package:vbr/modules/monthly_follow/controllers/monthly_follow_controller.dart';
import 'package:vbr/modules/monthly_follow/views/monthly_follow_view.dart';
import 'package:vbr/modules/mpt/controllers/mpt_controller.dart';
import 'package:vbr/modules/mpt/views/mpt_view.dart';
import 'package:vbr/modules/notifications/controllers/notifications_controller.dart';
import 'package:vbr/modules/notifications/views/notifications_view.dart';
import 'package:vbr/modules/pool/controllers/pool_controller.dart';
import 'package:vbr/modules/pool/views/pool_view.dart';
import 'package:vbr/modules/privacy/controllers/privacy_controller.dart';
import 'package:vbr/modules/privacy/views/privacy_view.dart';
import 'package:vbr/modules/result_proof/controllers/result_proof_controller.dart';
import 'package:vbr/modules/result_proof/views/result_proof_view.dart';
import 'package:vbr/modules/results_history/controllers/results_history_controller.dart';
import 'package:vbr/modules/results_history/views/results_history_view.dart';
import 'package:vbr/modules/select_country/controllers/select_country_controller.dart';
import 'package:vbr/modules/select_country/views/select_country_view.dart';
import 'package:vbr/modules/settings/controllers/settings_controller.dart';
import 'package:vbr/modules/settings/views/settings_view.dart';
import 'package:vbr/modules/terms/controllers/terms_controller.dart';
import 'package:vbr/modules/terms/views/terms_view.dart';
import 'package:vbr/modules/vip_watch/controllers/vip_watch_controller.dart';
import 'package:vbr/modules/vip_watch/views/vip_watch_view.dart';

class MockBannerAdService implements IAdService {
  @override
  bool isAdsEnabled = false;

  @override
  String get bannerAdUnitId => AdService.androidBannerTestId;

  @override
  String get rewardedAdUnitId => AdService.androidRewardedTestId;

  @override
  bool get isInterstitialLoaded => false;

  @override
  bool get isRewardedLoaded => false;

  @override
  Future<void> initialize() async {}

  @override
  void loadInterstitialAd() {}

  @override
  void showInterstitialAd({required VoidCallback onComplete}) {
    onComplete();
  }

  @override
  void loadRewardedAd() {}

  @override
  void showRewardedAd({
    required VoidCallback onComplete,
    void Function(RewardItem reward)? onUserEarnedReward,
  }) {
    onComplete();
  }

  @override
  void dispose() {}
}

void main() {
  late MockBannerAdService mockAdService;

  late PredictionRepository predRepo;
  late ResultsRepository resRepo;
  late AppRepository appRepo;

  setUp(() {
    Get.reset();
    Get.testMode = true;
    mockAdService = MockBannerAdService();
    Get.put<IAdService>(mockAdService);
    Get.put<SessionService>(SessionService());

    final predProvider = PredictionProvider();
    predRepo = PredictionRepository(provider: predProvider);
    Get.put<PredictionRepository>(predRepo);

    final resProvider = ResultsProvider();
    resRepo = ResultsRepository(provider: resProvider);
    Get.put<ResultsRepository>(resRepo);

    final appProvider = AppProvider();
    appRepo = AppRepository(provider: appProvider);
    Get.put<AppRepository>(appRepo);
  });

  tearDown(() {
    Get.reset();
  });

  group('1. AdMob Banner Configuration & Unit Tests', () {
    test('AdService configures production Android Banner Ad Unit ID and iOS fallback', () {
      expect(AdService.admobAppId, 'ca-app-pub-5842635374091990~3642784302');
      expect(AdService.androidBannerProdId, 'ca-app-pub-5842635374091990/9962322637');
      expect(AdService.androidBannerTestId, 'ca-app-pub-3940256099942544/6300978111');
      expect(AdService.iosBannerTestId, 'ca-app-pub-3940256099942544/2934735716');
    });

    test('AdService returns correct banner unit ID based on platform and build mode', () {
      final debugAdService = AdService(useProductionAdUnits: false);
      final prodAdService = AdService(useProductionAdUnits: true);
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        expect(debugAdService.bannerAdUnitId, equals(AdService.iosBannerTestId));
        expect(prodAdService.bannerAdUnitId, equals(AdService.iosBannerTestId));
      } else {
        expect(debugAdService.bannerAdUnitId, equals(AdService.androidBannerTestId));
        expect(prodAdService.bannerAdUnitId, equals(AdService.androidBannerProdId));
      }
    });

    testWidgets('AppBannerAdWidget renders SizedBox.shrink when ads are disabled (no blank container)', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppBannerAdWidget(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppBannerAdWidget), findsOneWidget);
      final widgetFinder = find.byType(AppBannerAdWidget);
      final RenderBox renderBox = tester.renderObject(widgetFinder);
      expect(renderBox.size.height, equals(0.0));
      expect(renderBox.size.width, equals(0.0));
    });

    testWidgets('BackgroundScaffold renders bottom banner when showBottomBannerAd is true', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: BackgroundScaffold(
            showBottomBannerAd: true,
            body: Center(child: Text('Scaffold Content')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppBannerAdWidget), findsOneWidget);
      expect(find.text('Scaffold Content'), findsOneWidget);
    });
  });

  group('2. Banner Ad Placement in Unused Spaces Across Mobile Screens', () {
    testWidgets('SelectCountryView contains banner ad in unused rectangular space below cards', (tester) async {
      final controller = SelectCountryController(adService: mockAdService);
      Get.put<SelectCountryController>(controller);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const SelectCountryView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SelectCountryView), findsOneWidget);
      expect(find.byType(AppBannerAdWidget), findsOneWidget);
      expect(find.text('Select Country'), findsOneWidget);
      expect(find.text('Result\nProof'), findsOneWidget);
    });

    testWidgets('CountryHomeView contains banner ad in unused space below segments', (tester) async {
      final controller = CountryHomeController();
      Get.put<CountryHomeController>(controller);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const CountryHomeView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CountryHomeView), findsOneWidget);
      expect(find.byType(AppBannerAdWidget), findsOneWidget);
    });

    testWidgets('IndiaHomeView contains banner ad in unused space below Kerala card', (tester) async {
      final controller = IndiaHomeController();
      Get.put<IndiaHomeController>(controller);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const IndiaHomeView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(IndiaHomeView), findsOneWidget);
      expect(find.byType(AppBannerAdWidget), findsOneWidget);
    });

    testWidgets('MptView contains banner ad below prediction cards and action buttons', (tester) async {
      final controller = MptController(repository: predRepo, adService: mockAdService);
      Get.put<MptController>(controller);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const MptView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MptView), findsOneWidget);
      expect(find.byType(AppBannerAdWidget), findsOneWidget);
    });

    testWidgets('PoolView contains banner ad below prediction cards and action buttons', (tester) async {
      final controller = PoolController(repository: predRepo, adService: mockAdService);
      Get.put<PoolController>(controller);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const PoolView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(PoolView), findsOneWidget);
      expect(find.byType(AppBannerAdWidget), findsOneWidget);
    });

    testWidgets('KeralaGuessingView contains banner ad below prediction cards and action buttons', (tester) async {
      final controller = KeralaGuessingController(repository: predRepo, adService: mockAdService);
      Get.put<KeralaGuessingController>(controller);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const KeralaGuessingView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(KeralaGuessingView), findsOneWidget);
      expect(find.byType(AppBannerAdWidget), findsOneWidget);
    });

    testWidgets('VipWatchView contains banner ad in unused rectangular space', (tester) async {
      final controller = VipWatchController(repository: predRepo);
      Get.put<VipWatchController>(controller);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const VipWatchView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(VipWatchView), findsOneWidget);
      expect(find.byType(AppBannerAdWidget), findsOneWidget);
    });

    testWidgets('MonthlyFollowView contains banner ad in unused rectangular space below image', (tester) async {
      final repo = Get.find<ResultsRepository>();
      final controller = MonthlyFollowController(repository: repo);
      Get.put<MonthlyFollowController>(controller);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const MonthlyFollowView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MonthlyFollowView), findsOneWidget);
      expect(find.byType(AppBannerAdWidget), findsOneWidget);
    });

    testWidgets('ResultProofView contains banner ad below verified proofs', (tester) async {
      final repo = Get.find<ResultsRepository>();
      final controller = ResultProofController(repository: repo);
      Get.put<ResultProofController>(controller);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const ResultProofView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ResultProofView), findsOneWidget);
      expect(find.byType(AppBannerAdWidget), findsOneWidget);
    });

    testWidgets('ResultsHistoryView, SettingsView, and NotificationsView contain banner ads', (tester) async {
      final resRepo = Get.find<ResultsRepository>();
      Get.put<ResultsHistoryController>(ResultsHistoryController(repository: resRepo));
      Get.put<SettingsController>(SettingsController());
      Get.put<NotificationsController>(NotificationsController(repository: appRepo));

      // SettingsView
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const SettingsView(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppBannerAdWidget), findsOneWidget);

      // ResultsHistoryView
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const ResultsHistoryView(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppBannerAdWidget), findsOneWidget);

      // NotificationsView
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const NotificationsView(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppBannerAdWidget), findsOneWidget);
    });

    testWidgets('AboutUsView, TermsView, and PrivacyView contain banner ads in unused space', (tester) async {
      Get.put<AboutUsController>(AboutUsController(repository: appRepo));
      Get.put<TermsController>(TermsController(repository: appRepo));
      Get.put<PrivacyController>(PrivacyController(repository: appRepo));

      // AboutUsView
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const AboutUsView(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppBannerAdWidget), findsOneWidget);

      // TermsView
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const TermsView(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppBannerAdWidget), findsOneWidget);

      // PrivacyView
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const PrivacyView(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppBannerAdWidget), findsOneWidget);
    });
  });

  group('3. Banner Ad Lifecycle & Route Navigation Tests', () {
    testWidgets('AppBannerAdWidget handles background/foreground and route push/pop safely', (tester) async {
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          navigatorObservers: [appBannerRouteObserver],
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const Scaffold(
                            body: AppBannerAdWidget(),
                          ),
                        ),
                      );
                    },
                    child: const Text('PushRoute'),
                  ),
                  const AppBannerAdWidget(),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Simulate app background and foreground transitions
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      // Simulate forward navigation covering first route and popping back
      await tester.tap(find.text('PushRoute'));
      await tester.pumpAndSettle();
      expect(find.byType(AppBannerAdWidget), findsOneWidget);

      Navigator.of(tester.element(find.byType(AppBannerAdWidget))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(AppBannerAdWidget), findsOneWidget);
    });

    test('diagnoseLoadError maps AdMob no-fill, approval, network, and config errors clearly', () {
      expect(
        AppBannerAdWidget.diagnoseLoadError(
          LoadAdError(3, 'com.google.android.gms.ads', 'Account not approved yet.', null),
        ),
        contains('pending approval'),
      );
      expect(
        AppBannerAdWidget.diagnoseLoadError(
          LoadAdError(3, 'com.google.android.gms.ads', 'No fill.', null),
        ),
        contains('No-fill'),
      );
      expect(
        AppBannerAdWidget.diagnoseLoadError(
          LoadAdError(2, 'com.google.android.gms.ads', 'Network Error', null),
        ),
        contains('Network connectivity'),
      );
      expect(
        AppBannerAdWidget.diagnoseLoadError(
          LoadAdError(0, 'com.google.android.gms.ads', 'Internal error.', null),
        ),
        contains('Internal AdMob'),
      );
      expect(
        AppBannerAdWidget.diagnoseLoadError(
          LoadAdError(1, 'com.google.android.gms.ads', 'Invalid request', null),
        ),
        contains('Invalid ad request'),
      );
      expect(
        AppBannerAdWidget.diagnoseLoadError(
          LoadAdError(8, 'com.google.android.gms.ads', 'App ID missing', null),
        ),
        contains('App ID'),
      );
    });

    testWidgets('AppBannerAdWidget reacts cleanly to network disconnect and reconnect events', (tester) async {
      final controller = StreamController<bool>.broadcast();
      final fakeNet = _FakeConnectivityService(controller.stream);
      addTearDown(controller.close);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          navigatorObservers: [appBannerRouteObserver],
          home: Scaffold(
            body: AppBannerAdWidget(
              adService: mockAdService,
              connectivityService: fakeNet,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      controller.add(false);
      await tester.pump();
      controller.add(true);
      await tester.pump();

      expect(find.byType(AppBannerAdWidget), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

class _FakeConnectivityService implements INetworkConnectivityService {
  final Stream<bool> _stream;
  bool connected = true;

  _FakeConnectivityService(this._stream);

  @override
  Stream<bool> get onConnectivityChanged => _stream;

  @override
  Future<bool> isConnected() async => connected;
}
