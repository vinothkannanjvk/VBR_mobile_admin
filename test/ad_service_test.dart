import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/routes/app_pages.dart';
import 'package:vbr/app/theme/app_theme.dart';
import 'package:vbr/core/services/ad_service.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/core/widgets/country_flag.dart';
import 'package:vbr/data/models/prediction_model.dart';
import 'package:vbr/data/providers/prediction_provider.dart';
import 'package:vbr/data/repositories/prediction_repository.dart';
import 'package:vbr/data/providers/results_provider.dart';
import 'package:vbr/data/repositories/results_repository.dart';
import 'package:vbr/modules/mpt/controllers/mpt_controller.dart';
import 'package:vbr/modules/mpt/views/mpt_view.dart';
import 'package:vbr/modules/pool/controllers/pool_controller.dart';
import 'package:vbr/modules/pool/views/pool_view.dart';
import 'package:vbr/modules/kerala_guessing/controllers/kerala_guessing_controller.dart';
import 'package:vbr/modules/kerala_guessing/views/kerala_guessing_view.dart';
import 'package:vbr/modules/vip_watch/controllers/vip_watch_controller.dart';
import 'package:vbr/modules/select_country/controllers/select_country_controller.dart';
import 'package:vbr/modules/select_country/views/select_country_view.dart';

/// Test mock implementation of IAdService for deterministic unit & widget tests.
class MockAdService implements IAdService {
  bool isInitialized = false;
  bool isAdLoaded = false;
  int loadCallCount = 0;
  int showCallCount = 0;
  bool shouldSimulateAdAvailable = true;

  @override
  bool get isAdsEnabled => false;

  @override
  String get bannerAdUnitId => 'ca-app-pub-3940256099942544/6300978111';

  @override
  bool get isInterstitialLoaded => isAdLoaded;

  @override
  Future<void> initialize() async {
    isInitialized = true;
  }

  @override
  void loadInterstitialAd() {
    loadCallCount++;
    if (shouldSimulateAdAvailable) {
      isAdLoaded = true;
    }
  }

  @override
  void showInterstitialAd({required VoidCallback onComplete}) {
    showCallCount++;
    if (isAdLoaded) {
      // Simulate ad shown and then user closed/skipped ad
      isAdLoaded = false;
      onComplete();
    } else {
      // Ad unavailable/failed: navigate directly without blocking
      onComplete();
    }
  }

  @override
  void dispose() {
    isAdLoaded = false;
  }
}

/// Mock that simulates an active full-screen ad waiting for user dismissal.
class DelayedMockAdService implements IAdService {
  int loadCallCount = 0;
  int showCallCount = 0;
  VoidCallback? _onDismiss;

  @override
  bool get isAdsEnabled => false;

  @override
  String get bannerAdUnitId => 'ca-app-pub-3940256099942544/6300978111';

  @override
  bool get isInterstitialLoaded => true;

  @override
  Future<void> initialize() async {}

  @override
  void loadInterstitialAd() {
    loadCallCount++;
  }

  @override
  void showInterstitialAd({required VoidCallback onComplete}) {
    showCallCount++;
    _onDismiss = onComplete;
  }

  void dismissAd() {
    _onDismiss?.call();
    _onDismiss = null;
  }

  @override
  void dispose() {}
}

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;
    final provider = PredictionProvider();
    final repository = PredictionRepository(provider: provider);
    repository.updatePrediction(const PredictionModel(
      id: 'mpt_malaysia',
      segment: 'mpt',
      country: CountryType.malaysia,
      countryName: 'Malaysia',
      date: '24 Nov 2026',
      baseNumbers: ['0875', '9087'],
      todayFocus: '9087',
      numbers3D: ['1', '23'],
    ));
    repository.updatePrediction(const PredictionModel(
      id: 'singapore_pools',
      segment: 'singapore_pools',
      country: CountryType.singapore,
      countryName: 'Singapore Pools',
      date: '24 Nov 2026',
      baseNumbers: ['7806'],
      todayFocus: '7806',
      numbers3D: ['1'],
    ));
    repository.updatePrediction(const PredictionModel(
      id: 'kerala_dear',
      segment: 'kerala_dear',
      country: CountryType.india,
      countryName: 'India',
      date: '24 Nov 2026',
      baseNumbers: ['3140'],
      todayFocus: '3140',
      abcNumbers: ['140'],
    ));
    Get.put<PredictionRepository>(repository);
    Get.put<ResultsRepository>(ResultsRepository(provider: ResultsProvider()));
    Get.put<SessionService>(SessionService());
  });

  tearDown(() {
    Get.reset();
  });

  group('AdService Unit & Configuration Tests', () {
    test('AdService contains official Google test ad unit IDs for Interstitial Video', () {
      expect(AdService.androidInterstitialVideoTestId, 'ca-app-pub-3940256099942544/8691691433');
      expect(AdService.iosInterstitialVideoTestId, 'ca-app-pub-3940256099942544/5135589807');
      expect(AdService.androidInterstitialTestId, 'ca-app-pub-3940256099942544/1033173712');
      expect(AdService.iosInterstitialTestId, 'ca-app-pub-3940256099942544/4411468910');
    });

    test('AdService executes onComplete callback directly when ad is not available', () {
      final adService = AdService();
      bool callbackExecuted = false;

      adService.showInterstitialAd(
        onComplete: () {
          callbackExecuted = true;
        },
      );

      expect(callbackExecuted, isTrue);
    });
  });

  group('SelectCountryController with AdMob Interstitial Ad Tests', () {
    test('Preloads interstitial ad on onInit', () {
      final mockAds = MockAdService();
      final controller = SelectCountryController(adService: mockAds);

      controller.onInit();
      expect(mockAds.loadCallCount, 1);
      expect(mockAds.isAdLoaded, isTrue);
    });

    test('Selecting Malaysia triggers interstitial ad and navigates to countryHome on ad dismissal', () {
      final mockAds = MockAdService();
      final session = Get.find<SessionService>();
      final controller = SelectCountryController(adService: mockAds);

      controller.onInit();
      controller.onSelectMalaysia();

      expect(session.selectedCountry.value, 'malaysia');
      expect(mockAds.showCallCount, 1);
    });

    test('Selecting Singapore triggers interstitial ad and updates session', () {
      final mockAds = MockAdService();
      final session = Get.find<SessionService>();
      final controller = SelectCountryController(adService: mockAds);

      controller.onInit();
      controller.onSelectSingapore();

      expect(session.selectedCountry.value, 'singapore');
      expect(mockAds.showCallCount, 1);
    });

    test('Selecting India triggers interstitial ad and updates session', () {
      final mockAds = MockAdService();
      final session = Get.find<SessionService>();
      final controller = SelectCountryController(adService: mockAds);

      controller.onInit();
      controller.onSelectIndia();

      expect(session.selectedCountry.value, 'india');
      expect(mockAds.showCallCount, 1);
    });

    test('When ad is unavailable or fails, user is not blocked and navigation proceeds', () {
      final mockAds = MockAdService()..shouldSimulateAdAvailable = false;
      final session = Get.find<SessionService>();
      final controller = SelectCountryController(adService: mockAds);

      controller.onInit();
      controller.onSelectMalaysia();

      expect(session.selectedCountry.value, 'malaysia');
      expect(mockAds.showCallCount, 1);
    });

    test('Rapid consecutive taps prevent duplicate ad displays and duplicate navigation triggers', () {
      final mockAds = DelayedMockAdService();
      final controller = SelectCountryController(adService: mockAds);

      controller.onInit();

      // Trigger first selection - ad is showing on screen
      controller.onSelectMalaysia();
      expect(controller.isNavigating.value, isTrue);
      expect(mockAds.showCallCount, 1);

      // Rapid second and third taps while ad is active on screen
      controller.onSelectMalaysia();
      controller.onSelectSingapore();

      // No duplicate ad request occurred
      expect(mockAds.showCallCount, 1);

      // User skips / closes the ad
      mockAds.dismissAd();
      expect(controller.isNavigating.value, isFalse);
    });
  });

  group('VIP Number Button AdMob Interstitial Tests - Malaysia (MptController)', () {
    test('Preloads interstitial ad on onInit', () {
      final mockAds = MockAdService();
      final controller = MptController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );

      controller.onInit();
      expect(mockAds.loadCallCount, 1);
      expect(mockAds.isAdLoaded, isTrue);
    });

    test('Clicking VIP Number button displays interstitial ad and updates session to Malaysia', () {
      final mockAds = MockAdService();
      final session = Get.find<SessionService>();
      final controller = MptController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );

      controller.onInit();
      controller.goToVipWatch();

      expect(session.selectedCountry.value, 'malaysia');
      expect(mockAds.showCallCount, 1);
      // Preloads next ad for when user returns
      expect(mockAds.loadCallCount, greaterThanOrEqualTo(2));
    });

    test('Rapid consecutive taps on VIP button prevent duplicate ad requests', () {
      final mockAds = DelayedMockAdService();
      final controller = MptController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );

      controller.onInit();
      controller.goToVipWatch();

      expect(controller.isNavigating.value, isTrue);
      expect(mockAds.showCallCount, 1);

      // Rapid consecutive tap
      controller.goToVipWatch();
      expect(mockAds.showCallCount, 1);

      // Dismiss ad
      mockAds.dismissAd();
      expect(controller.isNavigating.value, isFalse);
    });

    test('When ad fails or is unavailable, navigation proceeds directly without blocking', () {
      final mockAds = MockAdService()..shouldSimulateAdAvailable = false;
      final session = Get.find<SessionService>();
      final controller = MptController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );

      controller.onInit();
      controller.goToVipWatch();

      expect(session.selectedCountry.value, 'malaysia');
      expect(mockAds.showCallCount, 1);
      expect(controller.isNavigating.value, isFalse);
    });
  });

  group('VIP Number Button AdMob Interstitial Tests - Singapore (PoolController)', () {
    test('Preloads interstitial ad on onInit', () {
      final mockAds = MockAdService();
      final controller = PoolController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );

      controller.onInit();
      expect(mockAds.loadCallCount, 1);
      expect(mockAds.isAdLoaded, isTrue);
    });

    test('Clicking VIP Number button displays interstitial ad and updates session to Singapore', () {
      final mockAds = MockAdService();
      final session = Get.find<SessionService>();
      final controller = PoolController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );

      controller.onInit();
      controller.goToVipWatch();

      expect(session.selectedCountry.value, 'singapore');
      expect(mockAds.showCallCount, 1);
      expect(mockAds.loadCallCount, greaterThanOrEqualTo(2));
    });

    test('Rapid consecutive taps on VIP button prevent duplicate ad requests', () {
      final mockAds = DelayedMockAdService();
      final controller = PoolController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );

      controller.onInit();
      controller.goToVipWatch();

      expect(controller.isNavigating.value, isTrue);
      expect(mockAds.showCallCount, 1);

      // Rapid consecutive tap
      controller.goToVipWatch();
      expect(mockAds.showCallCount, 1);

      // Dismiss ad
      mockAds.dismissAd();
      expect(controller.isNavigating.value, isFalse);
    });
  });

  group('VIP Number Button AdMob Interstitial Tests - India (KeralaGuessingController)', () {
    test('Preloads interstitial ad on onInit', () {
      final mockAds = MockAdService();
      final controller = KeralaGuessingController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );

      controller.onInit();
      expect(mockAds.loadCallCount, 1);
      expect(mockAds.isAdLoaded, isTrue);
    });

    test('Clicking VIP Number button displays interstitial ad and updates session to India', () {
      final mockAds = MockAdService();
      final session = Get.find<SessionService>();
      final controller = KeralaGuessingController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );

      controller.onInit();
      controller.goToVipWatch();

      expect(session.selectedCountry.value, 'india');
      expect(mockAds.showCallCount, 1);
      expect(mockAds.loadCallCount, greaterThanOrEqualTo(2));
    });

    test('Rapid consecutive taps on VIP button prevent duplicate ad requests', () {
      final mockAds = DelayedMockAdService();
      final controller = KeralaGuessingController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );

      controller.onInit();
      controller.goToVipWatch();

      expect(controller.isNavigating.value, isTrue);
      expect(mockAds.showCallCount, 1);

      // Rapid consecutive tap
      controller.goToVipWatch();
      expect(mockAds.showCallCount, 1);

      // Dismiss ad
      mockAds.dismissAd();
      expect(controller.isNavigating.value, isFalse);
    });
  });

  group('SelectCountryView Widget & Ad Interaction Tests', () {
    testWidgets('Tapping country cards on SelectCountryView triggers AdMob ad flow smoothly', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final mockAds = MockAdService();
      Get.put<IAdService>(mockAds);
      Get.put<SelectCountryController>(SelectCountryController(adService: mockAds));

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const SelectCountryView(),
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // UI elements rendered cleanly
      expect(find.text('Select Country'), findsOneWidget);
      expect(find.text('Malaysia'), findsOneWidget);
      expect(find.text('Singapore'), findsOneWidget);
      expect(find.text('India'), findsOneWidget);
      expect(find.text('Result\nProof'), findsOneWidget);

      // Verify ad was preloaded
      expect(mockAds.loadCallCount, greaterThanOrEqualTo(1));

      // Tap Malaysia card
      await tester.tap(find.text('Malaysia'));
      await tester.pumpAndSettle();

      // Verified ad was shown
      expect(mockAds.showCallCount, 1);
      final session = Get.find<SessionService>();
      expect(session.selectedCountry.value, 'malaysia');
    });
  });

  group('VIP Number Watch Widget & Ad Interaction Tests', () {
    testWidgets('Tapping VIP Number Watch button on MptView triggers interstitial ad and navigates', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final mockAds = MockAdService();
      Get.put<IAdService>(mockAds);
      final mptCtrl = MptController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );
      Get.put<MptController>(mptCtrl);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const MptView(),
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Verify VIP Number Watch button exists
      final vipButton = find.text('VIP Number Watch');
      expect(vipButton, findsOneWidget);

      // Tap VIP Number Watch button
      await tester.tap(vipButton);
      await tester.pumpAndSettle();

      // Ad should have been displayed
      expect(mockAds.showCallCount, 1);
      final session = Get.find<SessionService>();
      expect(session.selectedCountry.value, 'malaysia');

      // VIP Watch view should be rendered showing Malaysia VIP Numbers
      expect(find.text('Today Focus Number'), findsOneWidget);
      expect(find.text('Malaysia'), findsOneWidget);
    });

    testWidgets('Tapping VIP Number Watch button on PoolView triggers interstitial ad and navigates', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final mockAds = MockAdService();
      Get.put<IAdService>(mockAds);
      final poolCtrl = PoolController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );
      Get.put<PoolController>(poolCtrl);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const PoolView(),
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Verify VIP Number Watch button exists
      final vipButton = find.text('VIP Number Watch');
      expect(vipButton, findsOneWidget);

      // Tap VIP Number Watch button
      await tester.tap(vipButton);
      await tester.pumpAndSettle();

      // Ad should have been displayed
      expect(mockAds.showCallCount, 1);
      final session = Get.find<SessionService>();
      expect(session.selectedCountry.value, 'singapore');

      // VIP Watch view should be rendered showing Singapore VIP Numbers
      expect(find.text('Today Focus Number'), findsOneWidget);
      expect(find.text('Singapore'), findsOneWidget);
    });

    testWidgets('Tapping VIP Number Watch button on KeralaGuessingView triggers interstitial ad and navigates', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final mockAds = MockAdService();
      Get.put<IAdService>(mockAds);
      final kgCtrl = KeralaGuessingController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );
      Get.put<KeralaGuessingController>(kgCtrl);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const KeralaGuessingView(),
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Verify VIP Number Watch button exists
      final vipButton = find.text('VIP Number Watch');
      expect(vipButton, findsOneWidget);

      // Seed dynamic India VIP values in VipWatchController
      final vipCtrl = VipWatchController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );
      vipCtrl.setIndiaVipNumbers(
        allBoard: '0',
        abc: '140',
        abAcBc: '10, 14, 40',
        d4: '3140',
      );
      Get.put<VipWatchController>(vipCtrl);

      // Tap VIP Number Watch button
      await tester.tap(vipButton);
      await tester.pumpAndSettle();

      // Ad should have been displayed
      expect(mockAds.showCallCount, 1);
      final session = Get.find<SessionService>();
      expect(session.selectedCountry.value, 'india');

      // VIP Watch view should be rendered showing India VIP Numbers
      expect(find.text('Dear and Kerala'), findsOneWidget);
      expect(find.text('All show match'), findsOneWidget);
    });

    testWidgets('Tapping Monthly and Weekly Follow Number button on MptView triggers interstitial ad and navigates', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final predRepo = PredictionRepository(provider: PredictionProvider());
      final resRepo = ResultsRepository(provider: ResultsProvider());
      Get.put<PredictionRepository>(predRepo);
      Get.put<ResultsRepository>(resRepo);

      final mockAds = MockAdService();
      Get.put<IAdService>(mockAds);
      final mptCtrl = MptController(
        repository: predRepo,
        adService: mockAds,
      );
      Get.put<MptController>(mptCtrl);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const MptView(),
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Verify Monthly and Weekly Follow Number button exists
      final followButton = find.text('Monthly and Weekly Follow Number  >');
      expect(followButton, findsOneWidget);

      // Scroll to button and tap
      await tester.ensureVisible(followButton);
      await tester.pumpAndSettle();
      await tester.tap(followButton);
      await tester.pumpAndSettle();

      // Ad should have been displayed
      expect(mockAds.showCallCount, 1);
      final session = Get.find<SessionService>();
      expect(session.selectedCountry.value, 'malaysia');

      // Monthly Follow view should be rendered
      expect(find.text('Monthly Follow Number'), findsWidgets);
    });

    testWidgets('Tapping Monthly and Weekly Follow Number button on PoolView triggers interstitial ad and navigates', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final predRepo = PredictionRepository(provider: PredictionProvider());
      final resRepo = ResultsRepository(provider: ResultsProvider());
      Get.put<PredictionRepository>(predRepo);
      Get.put<ResultsRepository>(resRepo);

      final mockAds = MockAdService();
      Get.put<IAdService>(mockAds);
      final poolCtrl = PoolController(
        repository: predRepo,
        adService: mockAds,
      );
      Get.put<PoolController>(poolCtrl);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const PoolView(),
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Verify Monthly and Weekly Follow Number button exists
      final followButton = find.text('Monthly and Weekly Follow Number  >');
      expect(followButton, findsOneWidget);

      // Scroll to button and tap
      await tester.ensureVisible(followButton);
      await tester.pumpAndSettle();
      await tester.tap(followButton);
      await tester.pumpAndSettle();

      // Ad should have been displayed
      expect(mockAds.showCallCount, 1);
      final session = Get.find<SessionService>();
      expect(session.selectedCountry.value, 'singapore');

      // Monthly Follow view should be rendered
      expect(find.text('Monthly Follow Number'), findsWidgets);
    });
  });

  group('Monthly and Weekly Follow Number Button AdMob Interstitial Tests - Malaysia (MptController)', () {
    test('Clicking Monthly Follow button displays interstitial ad and updates session', () {
      final mockAds = MockAdService();
      final session = Get.find<SessionService>();
      final controller = MptController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );

      controller.onInit();
      controller.goToMonthlyFollow();

      expect(session.selectedCountry.value, 'malaysia');
      expect(mockAds.showCallCount, 1);
      expect(mockAds.loadCallCount, greaterThanOrEqualTo(2));
    });

    test('Rapid consecutive taps on Monthly Follow button prevent duplicate ad requests', () {
      final mockAds = DelayedMockAdService();
      final controller = MptController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );

      controller.onInit();
      controller.goToMonthlyFollow();

      expect(controller.isNavigating.value, isTrue);
      expect(mockAds.showCallCount, 1);

      // Rapid consecutive tap
      controller.goToMonthlyFollow();
      expect(mockAds.showCallCount, 1);

      // Dismiss ad
      mockAds.dismissAd();
      expect(controller.isNavigating.value, isFalse);
    });

    test('When ad fails or is unavailable, navigation proceeds directly without blocking', () {
      final mockAds = MockAdService()..shouldSimulateAdAvailable = false;
      final session = Get.find<SessionService>();
      final controller = MptController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );

      controller.onInit();
      controller.goToMonthlyFollow();

      expect(session.selectedCountry.value, 'malaysia');
      expect(mockAds.showCallCount, 1);
      expect(controller.isNavigating.value, isFalse);
    });
  });

  group('Monthly and Weekly Follow Number Button AdMob Interstitial Tests - Singapore (PoolController)', () {
    test('Clicking Monthly Follow button displays interstitial ad and updates session', () {
      final mockAds = MockAdService();
      final session = Get.find<SessionService>();
      final controller = PoolController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );

      controller.onInit();
      controller.goToMonthlyFollow();

      expect(session.selectedCountry.value, 'singapore');
      expect(mockAds.showCallCount, 1);
      expect(mockAds.loadCallCount, greaterThanOrEqualTo(2));
    });

    test('Rapid consecutive taps on Monthly Follow button prevent duplicate ad requests', () {
      final mockAds = DelayedMockAdService();
      final controller = PoolController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );

      controller.onInit();
      controller.goToMonthlyFollow();

      expect(controller.isNavigating.value, isTrue);
      expect(mockAds.showCallCount, 1);

      // Rapid consecutive tap
      controller.goToMonthlyFollow();
      expect(mockAds.showCallCount, 1);

      // Dismiss ad
      mockAds.dismissAd();
      expect(controller.isNavigating.value, isFalse);
    });
  });

  group('Monthly and Weekly Follow Number Button AdMob Interstitial Tests - India (KeralaGuessingController)', () {
    test('Clicking Monthly Follow button displays interstitial ad and updates session', () {
      final mockAds = MockAdService();
      final session = Get.find<SessionService>();
      final controller = KeralaGuessingController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );

      controller.onInit();
      controller.goToMonthlyFollow();

      expect(session.selectedCountry.value, 'india');
      expect(mockAds.showCallCount, 1);
      expect(mockAds.loadCallCount, greaterThanOrEqualTo(2));
    });

    test('Rapid consecutive taps on Monthly Follow button prevent duplicate ad requests', () {
      final mockAds = DelayedMockAdService();
      final controller = KeralaGuessingController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );

      controller.onInit();
      controller.goToMonthlyFollow();

      expect(controller.isNavigating.value, isTrue);
      expect(mockAds.showCallCount, 1);

      // Rapid consecutive tap
      controller.goToMonthlyFollow();
      expect(mockAds.showCallCount, 1);

      // Dismiss ad
      mockAds.dismissAd();
      expect(controller.isNavigating.value, isFalse);
    });
  });

  group('Monthly and Weekly Follow Number Button AdMob Interstitial Tests - VipWatchController', () {
    test('Clicking Monthly Follow button displays interstitial ad and preloads next ad', () {
      final mockAds = MockAdService();
      final controller = VipWatchController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );

      controller.onInit();
      controller.goToMonthlyFollow();

      expect(mockAds.showCallCount, 1);
      expect(mockAds.loadCallCount, 1);
    });

    test('Rapid consecutive taps on Monthly Follow button prevent duplicate ad requests', () {
      final mockAds = DelayedMockAdService();
      final controller = VipWatchController(
        repository: Get.find<PredictionRepository>(),
        adService: mockAds,
      );

      controller.onInit();
      controller.goToMonthlyFollow();

      expect(controller.isNavigating.value, isTrue);
      expect(mockAds.showCallCount, 1);

      // Rapid consecutive tap
      controller.goToMonthlyFollow();
      expect(mockAds.showCallCount, 1);

      // Dismiss ad
      mockAds.dismissAd();
      expect(controller.isNavigating.value, isFalse);
    });
  });
}
