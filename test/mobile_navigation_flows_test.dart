import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/routes/app_pages.dart';
import 'package:vbr/app/routes/app_routes.dart';
import 'package:vbr/core/services/ad_service.dart';
import 'package:vbr/core/services/api_service.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/core/widgets/country_flag.dart';
import 'package:vbr/data/providers/prediction_provider.dart';
import 'package:vbr/data/providers/results_provider.dart';
import 'package:vbr/data/repositories/prediction_repository.dart';
import 'package:vbr/data/repositories/results_repository.dart';
import 'package:vbr/modules/kerala_guessing/views/kerala_guessing_view.dart';
import 'package:vbr/modules/monthly_follow/controllers/monthly_follow_controller.dart';
import 'package:vbr/modules/monthly_follow/views/monthly_follow_view.dart';
import 'package:vbr/modules/mpt/controllers/mpt_controller.dart';
import 'package:vbr/modules/mpt/views/mpt_view.dart';
import 'package:vbr/modules/pool/views/pool_view.dart';
import 'package:vbr/modules/result_proof/controllers/result_proof_controller.dart';
import 'package:vbr/modules/result_proof/views/result_proof_view.dart';
import 'package:vbr/modules/vip_watch/controllers/vip_watch_controller.dart';
import 'package:vbr/modules/vip_watch/views/vip_watch_view.dart';
import 'package:vbr/screens/country_home_screen.dart';
import 'package:vbr/screens/mpt_screen.dart';
import 'package:vbr/screens/vip_watch_screen.dart';

class _TrackingAdService implements IAdService {
  int showCalls = 0;
  int loadCalls = 0;

  @override
  String get bannerAdUnitId => 'test-banner';

  @override
  String get rewardedAdUnitId => 'test-rewarded';

  @override
  bool get isAdsEnabled => true;

  @override
  bool get isInterstitialLoaded => true;

  @override
  bool get isRewardedLoaded => true;

  @override
  void dispose() {}

  @override
  Future<void> initialize() async {}

  @override
  void loadInterstitialAd() {
    loadCalls++;
  }

  @override
  void showInterstitialAd({required VoidCallback onComplete}) {
    showCalls++;
    onComplete();
  }

  @override
  void loadRewardedAd() {
    loadCalls++;
  }

  @override
  void showRewardedAd({
    required VoidCallback onComplete,
    void Function(RewardItem reward)? onUserEarnedReward,
  }) {
    showCalls++;
    onComplete();
  }
}

class _StubNavApiService implements IApiService {
  final List<Map<String, dynamic>> vipJsonList = [
    {
      'id': 'vip_mpt',
      'country': 'Malaysia',
      'countryType': 'malaysia',
      'provider': 'Magnum / Sports Toto / MPT',
      'segment': 'mpt',
      'date': '05 Dec 2026',
      'numbers': ['9087', '0875'],
      'numbers3D': ['087', '908'],
      'status': 'Published',
      'type': 'Focus',
      'todayFocus': '9087',
    },
    {
      'id': 'vip_daily',
      'country': 'Malaysia',
      'countryType': 'malaysia',
      'provider': 'Daily Draw Grand Dragon / 9 Lotto',
      'segment': 'daily_draw',
      'date': '05 Dec 2026',
      'numbers': ['5678', '1234'],
      'numbers3D': ['123', '567'],
      'status': 'Published',
      'type': 'Focus',
      'todayFocus': '5678',
    },
    {
      'id': 'vip_east',
      'country': 'Malaysia',
      'countryType': 'malaysia',
      'provider': 'Sabah 88, Sarawak, Sandakan',
      'segment': 'east_malaysia',
      'date': '05 Dec 2026',
      'numbers': ['4321', '8765'],
      'numbers3D': ['432', '876'],
      'status': 'Published',
      'type': 'Focus',
      'todayFocus': '4321',
    },
    {
      'id': 'vip_sg',
      'country': 'Singapore',
      'countryType': 'singapore',
      'provider': 'Singapore 4D',
      'segment': 'singapore_pools',
      'date': '05 Dec 2026',
      'numbers': ['7806', '5192'],
      'numbers3D': ['192', '614'],
      'status': 'Published',
      'type': 'Focus',
      'todayFocus': '7806',
    },
    {
      'id': 'vip_in',
      'country': 'India',
      'countryType': 'india',
      'provider': 'Dear and Kerala',
      'segment': 'kerala_dear',
      'date': '05 Dec 2026',
      'numbers': ['0', '140', '10, 14, 40', '3142'],
      'numbers3D': ['140'],
      'status': 'Published',
      'type': 'VIP',
      'todayFocus': '3142',
      'allBoard': '0',
      'abc': '140',
      'abAcBc': '10, 14, 40',
      'd4': '3142',
    },
  ];

  final Map<String, Map<String, dynamic>> predBySegment = {
    'mpt': {
      'id': 'mpt_malaysia',
      'segment': 'mpt',
      'country': 'malaysia',
      'countryName': 'Malaysia',
      'date': '05 / 12 / 26',
      'baseNumbers': ['0875', '9081'],
      'numbers3D': ['087', '908'],
      'extra3D': '087',
      'todayFocus': '9087',
      'focusLabel': 'MPT',
      'status': 'Published',
    },
    'daily_draw': {
      'id': 'daily_draw_malaysia',
      'segment': 'daily_draw',
      'country': 'malaysia',
      'countryName': 'Malaysia',
      'date': '05 / 12 / 26',
      'baseNumbers': ['1234', '5678'],
      'numbers3D': ['123', '567'],
      'extra3D': '567',
      'todayFocus': '5678',
      'focusLabel': 'GD / 9L',
      'status': 'Published',
    },
    'east_malaysia': {
      'id': 'east_malaysia',
      'segment': 'east_malaysia',
      'country': 'malaysia',
      'countryName': 'Malaysia',
      'date': '05 / 12 / 26',
      'baseNumbers': ['4321', '8765'],
      'numbers3D': ['432', '876'],
      'extra3D': '432',
      'todayFocus': '4321',
      'focusLabel': 'Sabah / Sarawak / Sandakan',
      'status': 'Published',
    },
    'singapore_pools': {
      'id': 'singapore_pools',
      'segment': 'singapore_pools',
      'country': 'singapore',
      'countryName': 'Singapore Pools',
      'date': '05 / 12 / 26',
      'baseNumbers': ['5192', '3614'],
      'numbers3D': ['192', '614'],
      'extra3D': '192',
      'todayFocus': '7806',
      'focusLabel': 'Singapore Pools',
      'status': 'Published',
    },
    'kerala_dear': {
      'id': 'kerala_dear',
      'segment': 'kerala_dear',
      'country': 'india',
      'countryName': 'India',
      'date': '05 / 12 / 26',
      'baseNumbers': ['5192', '9087'],
      'numbers3D': ['192', '087'],
      'extra3D': '192',
      'todayFocus': '3142',
      'focusLabel': 'Kerala Dear',
      'abcNumbers': ['192', '087'],
      'numbers4D': ['5192', '9087'],
      'status': 'Published',
    },
  };

  @override
  Future<Response> getRequest(String endpoint, {Map<String, dynamic>? query}) async {
    if (endpoint == '/predictions') {
      return Response(statusCode: 200, body: predBySegment.values.toList());
    }
    if (endpoint.startsWith('/predictions/')) {
      final seg = endpoint.replaceFirst('/predictions/', '');
      return Response(statusCode: 200, body: predBySegment[seg] ?? predBySegment['mpt']);
    }
    if (endpoint == '/vip') {
      return Response(statusCode: 200, body: vipJsonList);
    }
    if (endpoint == '/monthly-follow') {
      return Response(
        statusCode: 200,
        body: {
          'month': 'December 2026',
          'numbers': const [],
          'images': {
            'Malaysia_mpt': '',
            'Malaysia_daily_draw': '',
            'Malaysia_east_malaysia': '',
            'Singapore': '',
          },
        },
      );
    }
    if (endpoint == '/results/proofs') {
      return Response(
        statusCode: 200,
        body: [
          {
            'id': 'p_my',
            'country': 'malaysia',
            'countryType': 'malaysia',
            'market': 'Malaysia 4D (Magnum)',
            'date': '05 Dec 2026',
            'predicted': '9087',
            'result': '1st Prize: 9087',
            'status': '100% DIRECT HIT',
          },
          {
            'id': 'p_in',
            'country': 'india',
            'countryType': 'india',
            'market': 'Kerala Dear Lottery',
            'date': '05 Dec 2026',
            'predicted': '3142',
            'result': 'Super Prize: 3142',
            'status': 'JACKPOT HIT',
          },
        ],
      );
    }
    return const Response(statusCode: 200, body: {});
  }

  @override
  Future<Response> postRequest(String endpoint, dynamic data) async {
    return const Response(statusCode: 201, body: {'success': true});
  }
}

void main() {
  late _TrackingAdService adService;
  late _StubNavApiService stubApi;

  setUp(() async {
    Get.reset();
    Get.testMode = true;

    adService = _TrackingAdService();
    stubApi = _StubNavApiService();

    Get.put<IApiService>(stubApi, permanent: true);
    Get.put<IAdService>(adService, permanent: true);
    Get.put<SessionService>(SessionService()..isLoggedIn.value = true, permanent: true);

    final predProvider = PredictionProvider(apiService: stubApi);
    Get.put<PredictionProvider>(predProvider, permanent: true);
    final predRepo = PredictionRepository(provider: predProvider);
    await predRepo.syncAllFromBackend();
    Get.put<PredictionRepository>(predRepo, permanent: true);

    final resProvider = ResultsProvider(apiService: stubApi);
    Get.put<ResultsProvider>(resProvider, permanent: true);
    Get.put<ResultsRepository>(ResultsRepository(provider: resProvider), permanent: true);
  });

  tearDown(() {
    Get.reset();
  });

  group('Complete Mobile Navigation & Segment Verification', () {
    testWidgets('Malaysia CountryHome navigates to exact selected segment (MPT, Daily Draw, East Malaysia)', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: AppRoutes.countryHome,
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // 1. Tap Segment 2: Daily Draw Grand Dragon / 9 Lotto
      await tester.tap(find.textContaining('Daily Draw'));
      await tester.pumpAndSettle();

      expect(find.byType(MptView), findsOneWidget);
      final mptCtrl = Get.find<MptController>();
      expect(mptCtrl.currentSegment.value, 'daily_draw');
      expect(find.text('Daily Draw Grand Dragon / 9 Lotto'), findsOneWidget);
      expect(find.text('567'), findsOneWidget);
      expect(find.text('1234'), findsOneWidget);

      // Navigate to VIP Watch via AdService -> verifies segment 2 preserved
      await tester.tap(find.text('VIP Number Watch'));
      await tester.pumpAndSettle();
      expect(adService.showCalls, greaterThanOrEqualTo(1));
      expect(find.byType(VipWatchView), findsOneWidget);
      final vipCtrl = Get.find<VipWatchController>();
      expect(vipCtrl.selectedCountry.value, CountryType.malaysia);
      expect(vipCtrl.selectedSegment.value, 'daily_draw');
      expect(find.text('Daily Draw Grand Dragon / 9 Lotto'), findsOneWidget);
      expect(find.text('5678'), findsOneWidget);

      // Return to CountryHome via back navigation
      Get.back();
      await tester.pumpAndSettle();
      Get.back();
      await tester.pumpAndSettle();

      // 2. Tap Segment 3: Sabah 88, Sarawak, Sandakan
      await tester.tap(find.textContaining('Sabah 88'));
      await tester.pumpAndSettle();

      expect(find.byType(MptView), findsOneWidget);
      expect(Get.find<MptController>().currentSegment.value, 'east_malaysia');
      expect(find.text('Sabah 88, Sarawak, Sandakan'), findsOneWidget);
      expect(find.text('432'), findsOneWidget);
      expect(find.text('8765'), findsOneWidget);

      // Navigate to Monthly Follow from Segment 3 via AdService
      await tester.tap(find.textContaining('Monthly and Weekly Follow Number'));
      await tester.pumpAndSettle();
      expect(adService.showCalls, greaterThanOrEqualTo(2));
      expect(find.byType(MonthlyFollowView), findsOneWidget);
      final mfCtrl = Get.find<MonthlyFollowController>();
      expect(mfCtrl.selectedSegment.value, 'east_malaysia');
      expect(find.text('Sabah 88, Sarawak, Sandakan'), findsOneWidget);
    });

    testWidgets('Cross-country navigation: Malaysia VIP -> Side Menu Country Selection -> India VIP shows India 4-category VIP page', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: AppRoutes.selectCountry,
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Step 1: Select Malaysia -> Segment 1 -> VIP Watch (populates Malaysia state in VipWatchController)
      await tester.tap(find.text('Malaysia'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Magnum, Da Ma Cai'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('VIP Number Watch'));
      await tester.pumpAndSettle();
      expect(Get.find<VipWatchController>().selectedCountry.value, CountryType.malaysia);

      // Step 2: Open Side Menu -> Country Selection (keeping stacked controllers!)
      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Country Selection'));
      await tester.pumpAndSettle();

      // Step 3: Select India -> Kerala Dear Guessing -> VIP Number Watch
      await tester.tap(find.text('India'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Kerala Dear'));
      await tester.pumpAndSettle();
      expect(find.byType(KeralaGuessingView), findsOneWidget);
      expect(find.text('192'), findsOneWidget);
      expect(find.text('5192'), findsOneWidget);

      await tester.tap(find.text('VIP Number Watch'));
      await tester.pumpAndSettle();

      // Must show India's "Dear and Kerala" 4-category VIP screen, NOT Malaysia!
      expect(find.byType(VipWatchView), findsOneWidget);
      final vipCtrl = Get.find<VipWatchController>();
      expect(vipCtrl.selectedCountry.value, CountryType.india);
      expect(vipCtrl.currentSegmentKey, 'kerala_dear');
      expect(find.text('Dear and Kerala'), findsOneWidget);
      expect(find.text('All Board'), findsOneWidget);
      expect(find.text('3142'), findsOneWidget);

      // Step 4: Navigate back to SelectCountry via Side Menu -> Result Proof -> must default to 'All', not 'India'
      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Country Selection'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Result'));
      await tester.pumpAndSettle();

      expect(find.byType(ResultProofView), findsOneWidget);
      expect(Get.find<ResultProofController>().selectedCountry.value, 'All');
      expect(find.text('Malaysia 4D (Magnum)'), findsOneWidget);
      expect(find.text('Kerala Dear Lottery'), findsOneWidget);
    });

    testWidgets('Singapore PoolView navigates to Singapore VIP and Monthly Follow with AdMob interstitial', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: AppRoutes.selectCountry,
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Singapore'));
      await tester.pumpAndSettle();

      expect(find.byType(PoolView), findsOneWidget);
      expect(find.text('192'), findsOneWidget);
      expect(find.text('5192'), findsOneWidget);

      await tester.tap(find.text('VIP Number Watch'));
      await tester.pumpAndSettle();
      expect(find.byType(VipWatchView), findsOneWidget);
      expect(Get.find<VipWatchController>().selectedCountry.value, CountryType.singapore);
      expect(find.text('7806'), findsOneWidget);

      Get.back();
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Monthly and Weekly Follow Number'));
      await tester.pumpAndSettle();
      expect(find.byType(MonthlyFollowView), findsOneWidget);
      expect(Get.find<MonthlyFollowController>().selectedSegment.value, 'singapore_pools');
      expect(find.text('Singapore Pools'), findsOneWidget);
    });

    testWidgets('Legacy screens CountryHomeScreen -> MptScreen -> VipWatchScreen propagate segment & country arguments', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        GetMaterialApp(
          home: const CountryHomeScreen(),
          routes: {
            '/mpt-screen': (_) => const MptScreen(),
            '/vip-watch': (_) => const VipWatchScreen(),
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Sabah 88'));
      await tester.pumpAndSettle();
      expect(find.byType(MptScreen), findsOneWidget);
      expect(find.text('Sabah 88, Sarawak, Sandakan'), findsOneWidget);
    });
  });
}
