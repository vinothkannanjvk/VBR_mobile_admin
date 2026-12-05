import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/core/services/ad_service.dart';
import 'package:vbr/core/services/admin_api_service.dart';
import 'package:vbr/core/services/api_service.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/core/widgets/country_flag.dart';
import 'package:vbr/data/providers/prediction_provider.dart';
import 'package:vbr/data/repositories/admin_repository.dart';
import 'package:vbr/data/repositories/prediction_repository.dart';
import 'package:vbr/modules/vip_watch/controllers/vip_watch_controller.dart';

class _FakeMobileApiService implements IApiService {
  List<Map<String, dynamic>> vipPayload;
  Map<String, Map<String, dynamic>> predBySegment;

  _FakeMobileApiService({
    required this.vipPayload,
    required this.predBySegment,
  });

  @override
  Future<Response> getRequest(String endpoint, {Map<String, dynamic>? query}) async {
    if (endpoint == '/predictions') {
      return Response(statusCode: 200, body: predBySegment.values.toList());
    }
    if (endpoint.startsWith('/predictions/')) {
      final seg = endpoint.replaceFirst('/predictions/', '');
      return Response(
        statusCode: 200,
        body: predBySegment[seg] ?? predBySegment.values.first,
      );
    }
    if (endpoint == '/vip') {
      return Response(statusCode: 200, body: List<Map<String, dynamic>>.from(vipPayload));
    }
    return const Response(statusCode: 404, body: {'message': 'Not found'});
  }

  @override
  Future<Response> postRequest(String endpoint, dynamic data) async {
    return const Response(statusCode: 200, body: {'ok': true});
  }
}

class _UnauthorizedAdminApiService implements IAdminApiService {
  int getVipCallCount = 0;

  @override
  Future<Response> getVipNumbers({String? country}) async {
    getVipCallCount++;
    return const Response(
      statusCode: 401,
      body: {'statusCode': 401, 'message': 'Unauthorized'},
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future.value(const Response(statusCode: 401));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeMobileApiService mobileApi;
  late _UnauthorizedAdminApiService adminApi401;
  late PredictionRepository predictionRepository;
  late AdminRepository adminRepository;
  late VipWatchController vipCtrl;

  setUp(() async {
    Get.reset();
    Get.testMode = true;

    mobileApi = _FakeMobileApiService(
      predBySegment: {
        'mpt': {
          'id': 'mpt_malaysia',
          'segment': 'mpt',
          'countryType': 'malaysia',
          'title': 'Magnum / Toto / MPT',
          'todayFocus': '1111',
          'date': '05 Dec 2026',
          'baseNumbers': ['1234'],
        },
        'daily_draw': {
          'id': 'daily_draw_malaysia',
          'segment': 'daily_draw',
          'countryType': 'malaysia',
          'title': 'Daily Draw',
          'todayFocus': '2222',
          'date': '05 Dec 2026',
          'baseNumbers': ['2345'],
        },
        'east_malaysia': {
          'id': 'east_malaysia',
          'segment': 'east_malaysia',
          'countryType': 'malaysia',
          'title': 'East Malaysia',
          'todayFocus': '3333',
          'date': '05 Dec 2026',
          'baseNumbers': ['3456'],
        },
        'singapore_pools': {
          'id': 'singapore_pools',
          'segment': 'singapore_pools',
          'countryType': 'singapore',
          'title': 'Singapore Pools',
          'todayFocus': '4444',
          'date': '05 Dec 2026',
          'baseNumbers': ['4567'],
        },
        'kerala_dear': {
          'id': 'kerala_dear',
          'segment': 'kerala_dear',
          'countryType': 'india',
          'title': 'Kerala Dear',
          'todayFocus': '5555',
          'date': '05 Dec 2026',
          'baseNumbers': ['5678'],
        },
      },
      vipPayload: [
        {
          'id': 'vip-mpt',
          'country': 'Malaysia',
          'countryType': 'malaysia',
          'provider': 'MPT',
          'segment': 'mpt',
          'date': '05 Dec 2026',
          'todayFocus': '1001',
          'numbers': ['1001'],
          'numbers3D': ['100'],
          'status': 'Published',
          'type': 'Focus',
        },
        {
          'id': 'vip-dd',
          'country': 'Malaysia',
          'countryType': 'malaysia',
          'provider': 'Daily Draw',
          'segment': 'daily_draw',
          'date': '05 Dec 2026',
          'todayFocus': '2002',
          'numbers': ['2002'],
          'numbers3D': ['200'],
          'status': 'Published',
          'type': 'Focus',
        },
        {
          'id': 'vip-em',
          'country': 'Malaysia',
          'countryType': 'malaysia',
          'provider': 'East Malaysia',
          'segment': 'east_malaysia',
          'date': '05 Dec 2026',
          'todayFocus': '3003',
          'numbers': ['3003'],
          'numbers3D': ['300'],
          'status': 'Published',
          'type': 'Focus',
        },
        {
          'id': 'vip-sg',
          'country': 'Singapore',
          'countryType': 'singapore',
          'provider': 'Singapore 4D',
          'segment': 'singapore_pools',
          'date': '05 Dec 2026',
          'todayFocus': '4004',
          'numbers': ['4004'],
          'numbers3D': ['400'],
          'status': 'Published',
          'type': 'Focus',
        },
        {
          'id': 'vip-in',
          'country': 'India',
          'countryType': 'india',
          'provider': 'Dear and Kerala',
          'segment': 'kerala_dear',
          'date': '05 Dec 2026',
          'todayFocus': '5005',
          'allBoard': '1',
          'abc': '111',
          'abAcBc': '11, 12, 13',
          'd4': '5005',
          'numbers': ['1', '111', '11, 12, 13', '5005'],
          'numbers3D': [],
          'status': 'Published',
          'type': 'VIP',
        },
      ],
    );

    adminApi401 = _UnauthorizedAdminApiService();
    predictionRepository = PredictionRepository(
      provider: PredictionProvider(apiService: mobileApi),
    );
    await predictionRepository.syncAllFromBackend();

    adminRepository = AdminRepository(apiService: adminApi401);
    Get.put<SessionService>(SessionService());
    Get.put<IAdService>(AdService());

    vipCtrl = VipWatchController(
      repository: predictionRepository,
      adminRepository: adminRepository,
    );
    Get.put<VipWatchController>(vipCtrl);
  });

  tearDown(() {
    Get.reset();
  });

  test('uses public /vip API (never 401 /admin/vip) and refreshes live updates without restart', () async {
    await vipCtrl.loadVipData(force: true);
    expect(adminApi401.getVipCallCount, 0);
    expect(vipCtrl.todayFocusNumber, '1001');

    // Admin updates VIP numbers for Malaysia (all 3 segments), Singapore, and India on backend
    mobileApi.vipPayload = [
      {
        'id': 'vip-mpt',
        'country': 'Malaysia',
        'countryType': 'malaysia',
        'provider': 'MPT',
        'segment': 'mpt',
        'date': '06 Dec 2026',
        'todayFocus': '9790',
        'numbers': ['9790'],
        'numbers3D': ['979'],
        'status': 'Published',
        'type': 'Focus',
      },
      {
        'id': 'vip-dd',
        'country': 'Malaysia',
        'countryType': 'malaysia',
        'provider': 'Daily Draw',
        'segment': 'daily_draw',
        'date': '06 Dec 2026',
        'todayFocus': '8780',
        'numbers': ['8780'],
        'numbers3D': ['878'],
        'status': 'Published',
        'type': 'Focus',
      },
      {
        'id': 'vip-em',
        'country': 'Malaysia',
        'countryType': 'malaysia',
        'provider': 'East Malaysia',
        'segment': 'east_malaysia',
        'date': '06 Dec 2026',
        'todayFocus': '7670',
        'numbers': ['7670'],
        'numbers3D': ['767'],
        'status': 'Published',
        'type': 'Focus',
      },
      {
        'id': 'vip-sg',
        'country': 'Singapore',
        'countryType': 'singapore',
        'provider': 'Singapore 4D',
        'segment': 'singapore_pools',
        'date': '06 Dec 2026',
        'todayFocus': '6560',
        'numbers': ['6560'],
        'numbers3D': ['656'],
        'status': 'Published',
        'type': 'Focus',
      },
      {
        'id': 'vip-in',
        'country': 'India',
        'countryType': 'india',
        'provider': 'Dear and Kerala',
        'segment': 'kerala_dear',
        'date': '06 Dec 2026',
        'todayFocus': '5450',
        'allBoard': '9',
        'abc': '999',
        'abAcBc': '90, 95, 59',
        'd4': '5450',
        'numbers': ['9', '999', '90, 95, 59', '5450'],
        'numbers3D': [],
        'status': 'Published',
        'type': 'VIP',
      },
    ];

    // 1. Silent auto-refresh while already on VIP Watch (MPT)
    await vipCtrl.loadVipData(silent: true);
    expect(adminApi401.getVipCallCount, 0);
    expect(vipCtrl.todayFocusNumber, '9790');
    expect(vipCtrl.date, '06 Dec 2026');

    // 2. Revisiting Daily Draw & East Malaysia via navigation arguments
    vipCtrl.syncFromNavigationArguments(
      args: {'country': 'malaysia', 'segment': 'daily_draw'},
    );
    await Future<void>.delayed(Duration.zero);
    expect(vipCtrl.todayFocusNumber, '8780');

    vipCtrl.syncFromNavigationArguments(
      args: {'country': 'malaysia', 'segment': 'east_malaysia'},
    );
    await Future<void>.delayed(Duration.zero);
    expect(vipCtrl.todayFocusNumber, '7670');

    // 3. Singapore VIP refresh on revisit & app resume
    vipCtrl.syncFromNavigationArguments(
      args: {'country': 'singapore', 'segment': 'singapore_pools'},
    );
    await Future<void>.delayed(Duration.zero);
    expect(vipCtrl.todayFocusNumber, '6560');

    // Simulate backend update while sitting on Singapore, followed by resume
    mobileApi.vipPayload[3]['todayFocus'] = '9911';
    vipCtrl.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await Future<void>.delayed(Duration.zero);
    expect(vipCtrl.todayFocusNumber, '9911');

    // 4. India VIP 4 categories refresh immediately
    vipCtrl.setCountry(CountryType.india);
    await vipCtrl.loadVipData(force: true);
    expect(vipCtrl.indiaAllBoard, '9');
    expect(vipCtrl.indiaAbc, '999');
    expect(vipCtrl.indiaAbAcBc, '90, 95, 59');
    expect(vipCtrl.india4D, '5450');
    expect(vipCtrl.errorMessage.value, isNull);
  });
}
