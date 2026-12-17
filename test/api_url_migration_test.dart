import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/core/constants/api_constants.dart';
import 'package:vbr/core/services/api_service.dart';
import 'package:vbr/data/providers/app_provider.dart';
import 'package:vbr/data/providers/prediction_provider.dart';
import 'package:vbr/data/providers/results_provider.dart';
import 'package:vbr/data/repositories/auth_repository.dart';

class _RecordingApiService implements IApiService {
  final List<String> recordedRequests = [];

  @override
  Future<Response> getRequest(String endpoint, {Map<String, dynamic>? query}) async {
    final normalized = ApiConstants.normalizeEndpoint(endpoint);
    recordedRequests.add('${ApiConstants.baseUrl}$normalized');
    if (normalized == ApiConstants.monthlyFollowEndpoint) {
      return const Response(statusCode: 200, body: {'success': true, 'data': {}});
    }
    if (normalized.startsWith('${ApiConstants.contentEndpoint}/')) {
      return const Response(statusCode: 200, body: {'title': 'Title', 'content': 'Body'});
    }
    if (normalized == '${ApiConstants.predictionsEndpoint}/mpt') {
      return const Response(statusCode: 200, body: {'success': true, 'data': {}});
    }
    return const Response(statusCode: 200, body: []);
  }

  @override
  Future<Response> postRequest(String endpoint, dynamic data) async {
    final normalized = ApiConstants.normalizeEndpoint(endpoint);
    recordedRequests.add('${ApiConstants.baseUrl}$normalized');
    return const Response(
      statusCode: 200,
      body: {
        'success': true,
        'data': {
          'user': {
            'id': 'u1',
            'name': 'User',
            'email': 'user@test.com',
            'phone': '+60123456789',
            'isVip': false,
          },
          'accessToken': 'tok_access',
          'refreshToken': 'tok_refresh',
        },
      },
    );
  }
}

void main() {
  tearDown(() {
    Get.reset();
  });

  group('Mobile API Base URL Migration Tests', () {
    test('ApiConstants points exclusively to new Bluehost VPS API base URL', () {
      expect(ApiConstants.apiBaseRoot, equals('https://hfa.ryr.mybluehost.me/vbr/api/'));
      expect(ApiConstants.sharedGatewayBase, equals('https://hfa.ryr.mybluehost.me/vbr'));
      expect(ApiConstants.baseUrl, equals('https://hfa.ryr.mybluehost.me/vbr/api/v1'));
      expect(ApiConstants.baseUrl, isNot(contains('azure')));
      expect(ApiConstants.baseUrl, isNot(contains('gentlerock')));
    });

    test('normalizeBaseUrl and normalizeEndpoint prevent double slashes and duplicate /api/', () {
      expect(
        ApiConstants.normalizeBaseUrl('https://hfa.ryr.mybluehost.me/vbr/api/'),
        equals('https://hfa.ryr.mybluehost.me/vbr/api/v1'),
      );
      expect(
        ApiConstants.normalizeBaseUrl('https://hfa.ryr.mybluehost.me/vbr/api/v1/'),
        equals('https://hfa.ryr.mybluehost.me/vbr/api/v1'),
      );
      expect(ApiConstants.normalizeEndpoint('/auth/login'), equals('/auth/login'));
      expect(ApiConstants.normalizeEndpoint('auth/login'), equals('/auth/login'));
      expect(ApiConstants.normalizeEndpoint('/api/v1/predictions'), equals('/predictions'));
      expect(ApiConstants.normalizeEndpoint('/api/results/proofs'), equals('/results/proofs'));
      expect(ApiConstants.normalizeEndpoint('///vip'), equals('/vip'));
    });

    test('resolveImageUrl resolves relative and legacy upload URLs cleanly under /vbr/uploads/', () {
      expect(
        ApiConstants.resolveImageUrl('/uploads/asset/123/proof.png'),
        equals('https://hfa.ryr.mybluehost.me/vbr/uploads/asset/123/proof.png'),
      );
      expect(
        ApiConstants.resolveImageUrl('uploads/follow.jpg'),
        equals('https://hfa.ryr.mybluehost.me/vbr/uploads/follow.jpg'),
      );
      expect(
        ApiConstants.resolveImageUrl('http://localhost:4000/uploads/old.png'),
        equals('https://hfa.ryr.mybluehost.me/vbr/uploads/old.png'),
      );
      expect(
        ApiConstants.resolveImageUrl(
          'https://vbr-api.gentlerock-8d88694a.centralindia.azurecontainerapps.io/uploads/asset/abc/img.jpg',
        ),
        equals('https://hfa.ryr.mybluehost.me/vbr/uploads/asset/abc/img.jpg'),
      );
      expect(
        ApiConstants.resolveImageUrl('https://hfa.ryr.mybluehost.me/vbr/uploads/asset/1/img.png'),
        equals('https://hfa.ryr.mybluehost.me/vbr/uploads/asset/1/img.png'),
      );
    });

    test('ApiService initializes httpClient.baseUrl with migrated URL', () {
      final service = ApiService();
      service.onInit();
      expect(service.httpClient.baseUrl, equals('https://hfa.ryr.mybluehost.me/vbr/api/v1'));
      expect(service.timeout, equals(const Duration(milliseconds: ApiConstants.connectTimeout)));
      expect(service.sendUserAgent, isTrue);
      expect(service.userAgent, equals('VBR-Mobile-Flutter/1.0'));
      expect(service, isA<GetxServiceMixin>());
    });

    test('classifyConnectionError distinguishes SSL clock, timeout, 5xx, and generic failures', () {
      expect(
        ApiService.classifyConnectionError(
          const Response(
            statusCode: null,
            statusText:
                'HandshakeException: Handshake error in client (OS Error: CERTIFICATE_VERIFY_FAILED: certificate is not yet valid)',
          ),
        ),
        contains('device date and time'),
      );
      expect(
        ApiService.classifyConnectionError(
          const Response(
            statusCode: null,
            statusText: 'TimeoutException after 0:00:30.000000: Future not completed',
          ),
        ),
        contains('timed out'),
      );
      expect(
        ApiService.classifyConnectionError(
          const Response(statusCode: 502, statusText: 'Bad Gateway', body: null),
        ),
        contains('HTTP 502'),
      );
      expect(
        ApiService.classifyConnectionError(
          const Response(statusCode: null, statusText: 'SocketException: Failed host lookup'),
        ),
        equals('Unable to connect to server. Please check your internet connection and try again.'),
      );
    });

    test('All mobile providers and auth repository build valid non-duplicate endpoint URLs', () async {
      final recorder = _RecordingApiService();
      final authRepo = AuthRepository(apiService: recorder);
      final predProvider = PredictionProvider(apiService: recorder);
      final resultsProvider = ResultsProvider(apiService: recorder);
      final appProvider = AppProvider(apiService: recorder);

      await authRepo.login(email: 'user@test.com', password: 'password123');
      await authRepo.register(
        fullName: 'Test User',
        email: 'user@test.com',
        phone: '+60123456789',
        password: 'password123',
      );
      await predProvider.fetchAllPredictions();
      await predProvider.fetchPredictionBySegment('mpt');
      await predProvider.fetchVipNumbers(country: 'Malaysia');
      await resultsProvider.fetchResults(country: 'Malaysia');
      await resultsProvider.fetchWinningProofs(country: 'Malaysia');
      await resultsProvider.fetchMonthlyFollow(segment: 'mpt', country: 'Malaysia');
      await appProvider.fetchNotifications(country: 'All');
      await appProvider.fetchAboutUs();

      expect(
        recorder.recordedRequests,
        containsAll([
          'https://hfa.ryr.mybluehost.me/vbr/api/v1/auth/login',
          'https://hfa.ryr.mybluehost.me/vbr/api/v1/auth/register',
          'https://hfa.ryr.mybluehost.me/vbr/api/v1/predictions',
          'https://hfa.ryr.mybluehost.me/vbr/api/v1/predictions/mpt',
          'https://hfa.ryr.mybluehost.me/vbr/api/v1/vip',
          'https://hfa.ryr.mybluehost.me/vbr/api/v1/results',
          'https://hfa.ryr.mybluehost.me/vbr/api/v1/results/proofs',
          'https://hfa.ryr.mybluehost.me/vbr/api/v1/monthly-follow',
          'https://hfa.ryr.mybluehost.me/vbr/api/v1/notifications',
          'https://hfa.ryr.mybluehost.me/vbr/api/v1/content/about_us',
        ]),
      );

      for (final url in recorder.recordedRequests) {
        expect(url, isNot(contains('/api/api/')));
        expect(url.replaceFirst('https://', ''), isNot(contains('//')));
      }
    });
  });
}
