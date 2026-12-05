import 'package:get/get.dart';
import '../constants/api_constants.dart';
import 'admin_session_service.dart';
import 'api_service.dart';

abstract class IAdminApiService {
  Future<Response> loginAdmin(String email, String password);
  Future<Response> getDashboard();
  Future<Response> getVipNumbers({String? country});
  Future<Response> saveVipNumbers(Map<String, dynamic> data);
  Future<Response> deleteVipNumbers(String id);
  Future<Response> getResults({String? country});
  Future<Response> saveResult(Map<String, dynamic> data);
  Future<Response> deleteResult(String id);
  Future<Response> getNotifications();
  Future<Response> sendNotification(Map<String, dynamic> data);
  Future<Response> getContent(String contentType);
  Future<Response> saveContent(Map<String, dynamic> data);
  Future<Response> getSettings();
  Future<Response> updateProfile(Map<String, dynamic> data);
  Future<Response> changePassword(Map<String, dynamic> data);
  Future<Response> updateAppSettings(Map<String, dynamic> data);
  Future<Response> toggleRole(String roleId, bool isActive);
  Future<Response> getPredictions({String? country, String? segment});
  Future<Response> savePredictions(Map<String, dynamic> data);
  Future<Response> uploadImage(Map<String, dynamic> data);
  Future<Response> getMonthlyFollow({String? country, String? segment});
  Future<Response> saveMonthlyFollowImage(Map<String, dynamic> data);
  Future<Response> deleteMonthlyFollowImage(String segmentKey);
  Future<Response> getProofs({String? country, String? segment});
  Future<Response> saveProof(Map<String, dynamic> data);
  Future<Response> deleteProof(String id);
}

class AdminApiService extends GetConnect implements IAdminApiService {
  final IApiService? fallbackApiService;

  AdminApiService({this.fallbackApiService});

  Future<bool>? _refreshInFlight;

  @override
  void onInit() {
    httpClient.baseUrl = ApiConstants.baseUrl;
    httpClient.timeout = const Duration(milliseconds: ApiConstants.connectTimeout);
    httpClient.maxAuthRetries = 1;
    httpClient.addRequestModifier<dynamic>((request) async {
      request.headers['Accept'] = 'application/json';
      request.headers['X-Admin-Client'] = 'VBR-Admin-Flutter';
      request.headers['Cache-Control'] = 'no-cache';
      request.headers['Pragma'] = 'no-cache';
      if (Get.isRegistered<AdminSessionService>()) {
        final session = Get.find<AdminSessionService>();
        if (session.accessToken.value == null || session.accessToken.value!.isEmpty) {
          await session.restoreAdminSession();
        }
        final token = session.accessToken.value;
        if (token != null && token.isNotEmpty) {
          request.headers['Authorization'] = 'Bearer $token';
        }
      }
      return request;
    });
    httpClient.addAuthenticator<dynamic>((request) async {
      // Never intercept the login call itself
      if (request.url.path.endsWith('/admin/auth/login')) {
        return request;
      }
      final refreshed = await _tryRefreshToken();
      if (refreshed && Get.isRegistered<AdminSessionService>()) {
        final newToken = Get.find<AdminSessionService>().accessToken.value;
        if (newToken != null && newToken.isNotEmpty) {
          request.headers['Authorization'] = 'Bearer $newToken';
        }
      }
      return request;
    });
    super.onInit();
  }

  Future<bool> _tryRefreshToken() {
    if (_refreshInFlight != null) return _refreshInFlight!;
    _refreshInFlight = _performTokenRefresh().whenComplete(() {
      _refreshInFlight = null;
    });
    return _refreshInFlight!;
  }

  Future<bool> _performTokenRefresh() async {
    if (!Get.isRegistered<AdminSessionService>()) return false;
    final session = Get.find<AdminSessionService>();
    if (session.refreshToken.value == null || session.refreshToken.value!.isEmpty) {
      await session.restoreAdminSession();
    }
    final refreshTok = session.refreshToken.value;
    if (refreshTok == null || refreshTok.isEmpty) return false;

    final client = GetHttpClient(
      baseUrl: ApiConstants.baseUrl,
      timeout: const Duration(milliseconds: ApiConstants.connectTimeout),
    );
    try {
      final res = await client.post(
        '/admin/auth/refresh',
        body: {'refreshToken': refreshTok},
        headers: {
          'Accept': 'application/json',
          'X-Admin-Client': 'VBR-Admin-Flutter',
        },
      );
      if (res.isOk) {
        final unwrapped = ApiService.unwrapData(res.body);
        if (unwrapped is Map) {
          final data = Map<String, dynamic>.from(unwrapped);
          final newAccess = (data['accessToken'] ?? data['token'])?.toString();
          final newRefresh = data['refreshToken']?.toString() ?? refreshTok;
          if (newAccess != null && newAccess.isNotEmpty) {
            session.saveAdminSession(
              name: session.adminName.value,
              email: session.adminEmail.value,
              role: session.adminRole.value,
              token: newAccess,
              refreshToken: newRefresh,
            );
            return true;
          }
        }
      }
      if (res.statusCode == 401 || res.statusCode == 403) {
        session.clearAdminSession();
      }
      return false;
    } catch (_) {
      return false;
    } finally {
      client.close();
    }
  }

  @override
  Future<Response> loginAdmin(String email, String password) async {
    try {
      return await post('/admin/auth/login', {
        'email': email,
        'password': password,
      });
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> getDashboard() async {
    try {
      return await get(ApiConstants.adminDashboardEndpoint);
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> getVipNumbers({String? country}) async {
    try {
      return await get(
        ApiConstants.adminVipEndpoint,
        query: country != null ? {'country': country} : null,
      );
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> saveVipNumbers(Map<String, dynamic> data) async {
    try {
      return await post(ApiConstants.adminVipEndpoint, data);
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> deleteVipNumbers(String id) async {
    try {
      return await delete('${ApiConstants.adminVipEndpoint}/$id');
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> getResults({String? country}) async {
    try {
      return await get(
        ApiConstants.adminResultsEndpoint,
        query: country != null ? {'country': country} : null,
      );
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> saveResult(Map<String, dynamic> data) async {
    try {
      return await post(ApiConstants.adminResultsEndpoint, data);
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> deleteResult(String id) async {
    try {
      return await delete('${ApiConstants.adminResultsEndpoint}/$id');
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> getNotifications() async {
    try {
      return await get(ApiConstants.adminNotificationsEndpoint);
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> sendNotification(Map<String, dynamic> data) async {
    try {
      return await post(ApiConstants.adminNotificationsEndpoint, data);
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> getContent(String contentType) async {
    try {
      return await get('${ApiConstants.adminContentEndpoint}/$contentType');
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> saveContent(Map<String, dynamic> data) async {
    try {
      return await post(ApiConstants.adminContentEndpoint, data);
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> getSettings() async {
    try {
      return await get(ApiConstants.adminSettingsEndpoint);
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> updateProfile(Map<String, dynamic> data) async {
    try {
      return await put('${ApiConstants.adminSettingsEndpoint}/profile', data);
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> changePassword(Map<String, dynamic> data) async {
    try {
      return await put('${ApiConstants.adminSettingsEndpoint}/password', data);
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> updateAppSettings(Map<String, dynamic> data) async {
    try {
      return await put('${ApiConstants.adminSettingsEndpoint}/app', data);
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> toggleRole(String roleId, bool isActive) async {
    try {
      return await put('${ApiConstants.adminRolesEndpoint}/$roleId', {'isActive': isActive});
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> getPredictions({String? country, String? segment}) async {
    try {
      final query = <String, dynamic>{};
      if (country != null) query['country'] = country;
      if (segment != null) query['segment'] = segment;
      return await get(
        ApiConstants.adminPredictionsEndpoint,
        query: query.isNotEmpty ? query : null,
      );
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> savePredictions(Map<String, dynamic> data) async {
    try {
      return await post(ApiConstants.adminPredictionsEndpoint, data);
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> uploadImage(Map<String, dynamic> data) async {
    try {
      final rawBytes = data['bytes'];
      if (rawBytes is List<int> && rawBytes.isNotEmpty) {
        final fileName = (data['fileName'] ?? 'image.jpg').toString();
        final folder = (data['folder'] ?? 'uploads').toString();
        final form = FormData({
          'file': MultipartFile(rawBytes, filename: fileName),
          'folder': folder,
        });
        return await post(ApiConstants.adminUploadEndpoint, form);
      }
      return await post(ApiConstants.adminUploadEndpoint, data);
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> getMonthlyFollow({String? country, String? segment}) async {
    try {
      final query = <String, dynamic>{};
      if (country != null && country.isNotEmpty) query['country'] = country;
      if (segment != null && segment.isNotEmpty) query['segment'] = segment;
      return await get(
        ApiConstants.adminMonthlyFollowEndpoint,
        query: query.isNotEmpty ? query : null,
      );
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> saveMonthlyFollowImage(Map<String, dynamic> data) async {
    try {
      return await post(ApiConstants.adminMonthlyFollowImagesEndpoint, data);
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> deleteMonthlyFollowImage(String segmentKey) async {
    try {
      return await delete('${ApiConstants.adminMonthlyFollowImagesEndpoint}/$segmentKey');
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> getProofs({String? country, String? segment}) async {
    try {
      final query = <String, dynamic>{};
      if (country != null && country.isNotEmpty) query['country'] = country;
      if (segment != null && segment.isNotEmpty) query['segment'] = segment;
      return await get(
        ApiConstants.adminResultsProofEndpoint,
        query: query.isNotEmpty ? query : null,
      );
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> saveProof(Map<String, dynamic> data) async {
    try {
      return await post(ApiConstants.adminResultsProofEndpoint, data);
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> deleteProof(String id) async {
    try {
      return await delete('${ApiConstants.adminResultsProofEndpoint}/$id');
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }
}
