import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/routes/app_pages.dart';
import 'package:vbr/app/theme/app_theme.dart';
import 'package:vbr/core/services/ad_service.dart';
import 'package:vbr/core/services/admin_api_service.dart';
import 'package:vbr/core/services/api_service.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/core/widgets/country_flag.dart';
import 'package:vbr/data/providers/prediction_provider.dart';
import 'package:vbr/data/providers/results_provider.dart';
import 'package:vbr/data/repositories/admin_repository.dart';
import 'package:vbr/data/repositories/prediction_repository.dart';
import 'package:vbr/data/repositories/results_repository.dart';
import 'package:vbr/modules/admin/controllers/admin_controller.dart';
import 'package:vbr/modules/kerala_guessing/controllers/kerala_guessing_controller.dart';
import 'package:vbr/modules/kerala_guessing/views/kerala_guessing_view.dart';
import 'package:vbr/modules/monthly_follow/controllers/monthly_follow_controller.dart';
import 'package:vbr/modules/mpt/controllers/mpt_controller.dart';
import 'package:vbr/modules/mpt/views/mpt_view.dart';
import 'package:vbr/modules/pool/controllers/pool_controller.dart';
import 'package:vbr/modules/pool/views/pool_view.dart';
import 'package:vbr/modules/result_proof/views/result_proof_view.dart';
import 'package:vbr/modules/select_country/controllers/select_country_controller.dart';
import 'package:vbr/modules/select_country/views/select_country_view.dart';
import 'package:vbr/modules/vip_watch/controllers/vip_watch_controller.dart';
import 'package:vbr/modules/vip_watch/views/vip_watch_view.dart';

class _FakeBackendApiService implements IApiService {
  final Map<String, Map<String, dynamic>> predictionsBySeg = {
    'mpt': {
      'id': 'mpt_malaysia',
      'segment': 'mpt',
      'country': 'malaysia',
      'countryName': 'Malaysia',
      'date': '05 Dec 2026',
      'baseNumbers': ['0875', '9087'],
      'todayFocus': '9087',
      'numbers3D': ['087', '908'],
      'status': 'Published',
    },
    'singapore_pools': {
      'id': 'singapore_pools',
      'segment': 'singapore_pools',
      'country': 'singapore',
      'countryName': 'Singapore Pools',
      'date': '06 Dec 2026',
      'baseNumbers': ['7806'],
      'todayFocus': '7806',
      'numbers3D': ['780'],
      'status': 'Published',
    },
    'kerala_dear': {
      'id': 'kerala_dear',
      'segment': 'kerala_dear',
      'country': 'india',
      'countryName': 'India',
      'date': '07 Dec 2026',
      'baseNumbers': ['5192'],
      'todayFocus': '5192',
      'abcNumbers': ['192'],
      'numbers4D': ['5192'],
      'status': 'Published',
    },
  };

  final List<Map<String, dynamic>> vipItems = [
    {
      'id': 'v1',
      'country': 'Malaysia',
      'provider': 'Magnum / Sports Toto / MPT',
      'segment': 'mpt',
      'date': '05 Dec 2026',
      'numbers': ['9087'],
      'status': 'Published',
      'type': 'Focus',
      'todayFocus': '9087',
    },
    {
      'id': 'v2',
      'country': 'Singapore',
      'provider': 'Singapore 4D',
      'segment': 'singapore_pools',
      'date': '06 Dec 2026',
      'numbers': ['7806'],
      'status': 'Published',
      'type': 'Focus',
      'todayFocus': '7806',
    },
    {
      'id': 'v3',
      'country': 'India',
      'provider': 'Dear and Kerala',
      'segment': 'kerala_dear',
      'date': '07 Dec 2026',
      'numbers': ['0', '140', '10, 14', '5192'],
      'status': 'Published',
      'type': 'VIP',
      'todayFocus': '5192',
      'allBoard': '0',
      'abc': '140',
      'abAcBc': '10, 14',
      'd4': '5192',
    },
  ];

  String monthlyFollowMonth = 'December 2026';

  @override
  Future<Response> getRequest(String endpoint, {Map<String, dynamic>? query}) async {
    if (endpoint == '/predictions') {
      return Response(statusCode: 200, body: predictionsBySeg.values.toList());
    }
    if (endpoint.startsWith('/predictions/')) {
      final seg = endpoint.replaceFirst('/predictions/', '');
      return Response(statusCode: 200, body: predictionsBySeg[seg] ?? predictionsBySeg['mpt']);
    }
    if (endpoint == '/vip') {
      final country = query?['country']?.toString().toLowerCase();
      if (country != null && country.isNotEmpty) {
        return Response(
          statusCode: 200,
          body: vipItems.where((v) => v['country'].toString().toLowerCase() == country).toList(),
        );
      }
      return Response(statusCode: 200, body: vipItems);
    }
    if (endpoint == '/monthly-follow') {
      return Response(
        statusCode: 200,
        body: {
          'month': monthlyFollowMonth,
          'imageUrl': '',
          'numbers': [],
        },
      );
    }
    return const Response(statusCode: 200, body: {});
  }

  @override
  Future<Response> postRequest(String endpoint, dynamic data) async {
    return const Response(statusCode: 200, body: {'success': true});
  }
}

class _FakeAdminApiService implements IAdminApiService {
  final _FakeBackendApiService backend;
  _FakeAdminApiService(this.backend);

  @override
  Future<Response> getPredictions({String? country, String? segment}) =>
      backend.getRequest('/predictions');

  @override
  Future<Response> savePredictions(Map<String, dynamic> data) async {
    final seg = (data['segment'] ?? 'mpt').toString();
    final existing = Map<String, dynamic>.from(backend.predictionsBySeg[seg] ?? {});
    final updated = {...existing, ...data};
    backend.predictionsBySeg[seg] = updated;
    for (final v in backend.vipItems) {
      if (v['segment'] == seg && (updated['date'] ?? '').toString().isNotEmpty) {
        v['date'] = updated['date'];
      }
    }
    return Response(statusCode: 200, body: updated);
  }

  @override
  Future<Response> getVipNumbers({String? country}) =>
      backend.getRequest('/vip', query: country != null ? {'country': country} : null);

  @override
  Future<Response> saveVipNumbers(Map<String, dynamic> data) async {
    final seg = (data['segment'] ?? 'mpt').toString();
    final item = Map<String, dynamic>.from(data);
    backend.vipItems.insert(0, item);
    if (backend.predictionsBySeg.containsKey(seg) && (item['date'] ?? '').toString().isNotEmpty) {
      backend.predictionsBySeg[seg]!['date'] = item['date'];
    }
    return Response(statusCode: 200, body: item);
  }

  @override
  Future<Response> getDashboard() async => const Response(statusCode: 200, body: {});
  @override
  Future<Response> deleteVipNumbers(String id) async => const Response(statusCode: 200, body: {'success': true});
  @override
  Future<Response> getResults({String? country}) async => const Response(statusCode: 200, body: []);
  @override
  Future<Response> saveResult(Map<String, dynamic> data) async => Response(statusCode: 200, body: data);
  @override
  Future<Response> deleteResult(String id) async => const Response(statusCode: 200, body: {'success': true});
  @override
  Future<Response> getNotifications() async => const Response(statusCode: 200, body: []);
  @override
  Future<Response> sendNotification(Map<String, dynamic> data) async => Response(statusCode: 200, body: data);
  @override
  Future<Response> getContent(String contentType) async => const Response(statusCode: 200, body: {});
  @override
  Future<Response> saveContent(Map<String, dynamic> data) async => Response(statusCode: 200, body: data);
  @override
  Future<Response> getSettings() async => const Response(statusCode: 200, body: {});
  @override
  Future<Response> updateProfile(Map<String, dynamic> data) async => const Response(statusCode: 200, body: {'success': true});
  @override
  Future<Response> changePassword(Map<String, dynamic> data) async => const Response(statusCode: 200, body: {'success': true});
  @override
  Future<Response> updateAppSettings(Map<String, dynamic> data) async => const Response(statusCode: 200, body: {'success': true});
  @override
  Future<Response> toggleRole(String roleId, bool isActive) async => const Response(statusCode: 200, body: {'success': true});
  @override
  Future<Response> loginAdmin(String email, String password) async =>
      const Response(statusCode: 200, body: {'accessToken': 'test-token'});
  @override
  Future<Response> uploadImage(Map<String, dynamic> data) async => const Response(statusCode: 200, body: {});
  @override
  Future<Response> getMonthlyFollow({String? country, String? segment}) async =>
      const Response(statusCode: 200, body: {'images': []});
  @override
  Future<Response> saveMonthlyFollowImage(Map<String, dynamic> data) async => const Response(statusCode: 200, body: {});
  @override
  Future<Response> deleteMonthlyFollowImage(String segmentKey) async => const Response(statusCode: 200, body: {});
  @override
  Future<Response> getProofs({String? country, String? segment}) async => const Response(statusCode: 200, body: []);
  @override
  Future<Response> saveProof(Map<String, dynamic> data) async => const Response(statusCode: 200, body: {});
  @override
  Future<Response> deleteProof(String id) async => const Response(statusCode: 200, body: {});
}

class _MockAdService implements IAdService {
  bool isAdLoaded = false;
  bool shouldSimulateAdAvailable = true;
  int loadCallCount = 0;
  int showCallCount = 0;
  VoidCallback? pendingOnComplete;
  bool holdCompletion = false;

  @override
  bool get isAdsEnabled => false;

  @override
  String get bannerAdUnitId => AdService.androidBannerTestId;

  @override
  String get rewardedAdUnitId => AdService.androidRewardedTestId;

  @override
  bool get isInterstitialLoaded => isAdLoaded;

  @override
  bool get isRewardedLoaded => isAdLoaded;

  @override
  Future<void> initialize() async {}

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
    if (holdCompletion) {
      pendingOnComplete = onComplete;
      return;
    }
    if (isAdLoaded) {
      isAdLoaded = false;
    }
    onComplete();
  }

  @override
  void loadRewardedAd() {
    loadCallCount++;
  }

  @override
  void showRewardedAd({
    required VoidCallback onComplete,
    void Function(RewardItem reward)? onUserEarnedReward,
  }) {
    showCallCount++;
    if (holdCompletion) {
      pendingOnComplete = onComplete;
      return;
    }
    onComplete();
  }

  void completeAd() {
    isAdLoaded = false;
    pendingOnComplete?.call();
    pendingOnComplete = null;
  }

  @override
  void dispose() {
    isAdLoaded = false;
    pendingOnComplete = null;
  }
}

void main() {
  late _FakeBackendApiService fakeApi;
  late PredictionRepository predictionRepo;
  late ResultsRepository resultsRepo;

  setUp(() {
    Get.reset();
    Get.testMode = true;
    fakeApi = _FakeBackendApiService();
    predictionRepo = PredictionRepository(
      provider: PredictionProvider(apiService: fakeApi),
    );
    resultsRepo = ResultsRepository(
      provider: ResultsProvider(apiService: fakeApi),
    );

    Get.put<IApiService>(fakeApi);
    Get.put<PredictionRepository>(predictionRepo);
    Get.put<ResultsRepository>(resultsRepo);
    Get.put<SessionService>(SessionService());
  });

  tearDown(() {
    Get.reset();
  });

  group('1. Admin-Driven API Date Synchronization Tests', () {
    testWidgets('Malaysia (MptView), Singapore (PoolView), and India (KeralaGuessingView) display admin-selected dates from API (not DateTime.now)', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final mptCtrl = Get.put(MptController(repository: predictionRepo, adService: _MockAdService()));
      await tester.pumpWidget(GetMaterialApp(theme: AppTheme.darkTheme, home: const MptView(), getPages: AppPages.routes));
      await tester.pumpAndSettle();
      expect(mptCtrl.prediction.value.date, '05 Dec 2026');
      expect(find.text('05 Dec 2026'), findsOneWidget);

      // Admin updates Malaysia prediction date on backend -> refresh reflects it immediately
      fakeApi.predictionsBySeg['mpt']!['date'] = '15 Jan 2027';
      await mptCtrl.refreshPrediction(force: true);
      await tester.pumpAndSettle();
      expect(find.text('15 Jan 2027'), findsOneWidget);

      final poolCtrl = Get.put(PoolController(repository: predictionRepo, adService: _MockAdService()));
      await tester.pumpWidget(GetMaterialApp(theme: AppTheme.darkTheme, home: const PoolView(), getPages: AppPages.routes));
      await tester.pumpAndSettle();
      expect(poolCtrl.prediction.value.date, '06 Dec 2026');
      expect(find.text('06 Dec 2026'), findsOneWidget);

      final keralaCtrl = Get.put(KeralaGuessingController(repository: predictionRepo, adService: _MockAdService()));
      await tester.pumpWidget(GetMaterialApp(theme: AppTheme.darkTheme, home: const KeralaGuessingView(), getPages: AppPages.routes));
      await tester.pumpAndSettle();
      expect(keralaCtrl.prediction.value.date, '07 Dec 2026');
      expect(find.text('07 Dec 2026'), findsOneWidget);
    });

    testWidgets('VipWatchView displays admin VIP/API date for India, Malaysia, and Singapore without DateTime.now or year overrides', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      Get.find<SessionService>().updateSelectedCountry('india');
      final controller = Get.put(VipWatchController(repository: predictionRepo, adService: _MockAdService()));

      await tester.pumpWidget(GetMaterialApp(theme: AppTheme.darkTheme, home: const VipWatchView(), getPages: AppPages.routes));
      await tester.pumpAndSettle();

      expect(controller.indiaVipDate, '07 Dec 2026');
      expect(find.text('07 Dec 2026'), findsOneWidget);

      controller.setCountry(CountryType.malaysia);
      await tester.pumpAndSettle();
      expect(controller.date, '05 Dec 2026');
      expect(find.text('05 Dec 2026'), findsOneWidget);

      controller.setCountry(CountryType.singapore);
      await tester.pumpAndSettle();
      expect(controller.date, '06 Dec 2026');
      expect(find.text('06 Dec 2026'), findsOneWidget);

      // Admin updates India VIP date via API -> refresh reflects new year/date directly
      fakeApi.vipItems[2]['date'] = '01 / 02 / 2027';
      fakeApi.predictionsBySeg['kerala_dear']!['date'] = '01 / 02 / 2027';
      controller.setCountry(CountryType.india);
      await tester.pumpAndSettle();
      expect(controller.indiaVipDate, '01 / 02 / 2027');
      expect(find.text('01 / 02 / 2027'), findsOneWidget);
    });

    test('AdminController editing predictionDate and vipDate saves and syncs to mobile PredictionRepository & VipWatchController', () async {
      final adminRepo = AdminRepository(apiService: _FakeAdminApiService(fakeApi));
      final adminCtrl = AdminController(repository: adminRepo, predictionRepository: predictionRepo);
      await adminCtrl.loadPredictions();
      await adminCtrl.loadVipNumbers();

      final mptCtrl = Get.put(MptController(repository: predictionRepo, adService: _MockAdService()));
      final vipCtrl = Get.put(VipWatchController(repository: predictionRepo, adService: _MockAdService()));

      // Admin changes Malaysia MPT draw date and publishes
      adminCtrl.onPredictionCountryChanged('Malaysia');
      adminCtrl.setPredictionDate('18 Dec 2026');
      await adminCtrl.publishPredictions();

      expect(predictionRepo.getMptPrediction().date, '18 Dec 2026');
      expect(mptCtrl.prediction.value.date, '18 Dec 2026');

      // Admin changes Singapore VIP date and saves
      adminCtrl.setVipCountry('Singapore');
      await adminCtrl.setVipDate('19 Dec 2026');

      expect(adminCtrl.vipDate.value, '19 Dec 2026');
      expect(predictionRepo.getSingaporePoolPrediction().date, '19 Dec 2026');
      vipCtrl.setCountry(CountryType.singapore);
      expect(vipCtrl.date, '19 Dec 2026');
    });

    test('MonthlyFollowController displays month from API (not hardcoded or DateTime.now) and steps months cleanly', () async {
      fakeApi.monthlyFollowMonth = 'January 2027';
      final controller = MonthlyFollowController(repository: resultsRepo);
      controller.onInit();
      await Future<void>.delayed(Duration.zero);

      expect(controller.currentMonth.value, 'January 2027');

      controller.previousMonth();
      expect(controller.currentMonth.value, 'December 2026');

      controller.nextMonth();
      expect(controller.currentMonth.value, 'January 2027');
    });
  });

  group('2. Result & Proof Google AdMob Integration Tests', () {
    test('Clicking Result & Proof shows AdMob interstitial ad, prevents rapid duplicate taps, and preloads next ad', () {
      final mockAds = _MockAdService()..holdCompletion = true;
      final controller = SelectCountryController(adService: mockAds);
      controller.onInit();

      expect(mockAds.loadCallCount, 1);

      controller.onSelectResultProof();
      expect(mockAds.showCallCount, 1);
      expect(controller.isNavigating.value, isTrue);

      controller.onSelectResultProof();
      expect(mockAds.showCallCount, 1);

      mockAds.completeAd();
      expect(controller.isNavigating.value, isFalse);
      expect(mockAds.loadCallCount, 2);
    });

    test('When Result & Proof ad fails or is unavailable, user still navigates without blocking', () {
      final mockAds = _MockAdService()..shouldSimulateAdAvailable = false;
      final controller = SelectCountryController(adService: mockAds);
      controller.onInit();

      controller.onSelectResultProof();
      expect(mockAds.showCallCount, 1);
      expect(controller.isNavigating.value, isFalse);
    });

    testWidgets('Tapping Result Proof card in SelectCountryView shows video ad and navigates to ResultProofView on completion', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final mockAds = _MockAdService()..holdCompletion = true;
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

      final resultProofBtn = find.text('Result\nProof');
      expect(resultProofBtn, findsOneWidget);

      await tester.ensureVisible(resultProofBtn);
      await tester.tap(resultProofBtn);
      await tester.pump();

      expect(mockAds.showCallCount, 1);
      expect(find.byType(ResultProofView), findsNothing);

      mockAds.completeAd();
      await tester.pumpAndSettle();

      expect(find.byType(ResultProofView), findsOneWidget);
    });
  });
}
