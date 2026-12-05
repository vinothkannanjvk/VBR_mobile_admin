import 'package:get/get.dart';
import '../constants/api_constants.dart';
import 'api_service.dart';

abstract class IAdminApiService {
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
  Future<Response> saveMonthlyFollowImage(Map<String, dynamic> data);
  Future<Response> deleteMonthlyFollowImage(String segmentKey);
  Future<Response> saveProof(Map<String, dynamic> data);
  Future<Response> deleteProof(String id);
}

class AdminApiService extends GetConnect implements IAdminApiService {
  final IApiService? fallbackApiService;

  AdminApiService({this.fallbackApiService});

  @override
  void onInit() {
    httpClient.baseUrl = ApiConstants.baseUrl;
    httpClient.timeout = const Duration(milliseconds: ApiConstants.connectTimeout);
    httpClient.addRequestModifier<dynamic>((request) {
      request.headers['Accept'] = 'application/json';
      request.headers['X-Admin-Client'] = 'VBR-Admin-Flutter';
      request.headers['Cache-Control'] = 'no-cache';
      request.headers['Pragma'] = 'no-cache';
      return request;
    });
    super.onInit();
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
      return await put('${ApiConstants.adminRolesEndpoint}/$roleId', {'is_active': isActive});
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
      return await post(ApiConstants.adminUploadEndpoint, data);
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
