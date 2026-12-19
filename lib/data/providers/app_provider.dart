import 'package:get/get.dart';
import '../../core/constants/api_constants.dart';
import '../../core/services/api_service.dart';
import '../../core/services/session_service.dart';
import '../models/notification_model.dart';

class AppProvider {
  final IApiService? apiService;

  AppProvider({this.apiService});

  List<NotificationModel> getNotifications() => const [];

  Future<List<NotificationModel>> fetchNotifications({String? country}) async {
    if (apiService == null) return const [];
    final query = (country != null && country.isNotEmpty && country.toLowerCase() != 'all')
        ? {'country': country}
        : null;
    final res = await apiService!.getRequest(ApiConstants.notificationsEndpoint, query: query);
    if (!res.isOk || res.hasError) {
      throw Exception('Failed to load notifications (${res.statusCode ?? 'network error'})');
    }
    final list = ApiService.unwrapList(res.body);
    return list
        .map((e) => NotificationModel.fromJson(
              Map<String, dynamic>.from(e as Map),
              country: country,
            ))
        .toList();
  }

  Future<bool> markNotificationAsRead(String id) async {
    if (apiService == null) return true;
    try {
      final res = await apiService!.postRequest('/notifications/read', {'id': id});
      return res.isOk && !res.hasError;
    } catch (_) {
      return false;
    }
  }

  Future<bool> registerDeviceToken({
    required String token,
    String platform = 'android',
    String? country,
    String? userId,
  }) async {
    if (apiService == null || token.trim().isEmpty) return false;
    try {
      final res = await apiService!.postRequest(
        '${ApiConstants.notificationsEndpoint}/device-token',
        {
          'token': token.trim(),
          'platform': platform,
          if (country != null && country.trim().isNotEmpty)
            'country': country.trim().toLowerCase(),
          if (userId != null && userId.trim().isNotEmpty) 'userId': userId.trim(),
        },
      );
      return res.isOk && !res.hasError;
    } catch (_) {
      return false;
    }
  }

  Map<String, dynamic> getUserProfile() {
    if (Get.isRegistered<SessionService>()) {
      final user = Get.find<SessionService>().currentUser.value;
      if (user != null) {
        return {
          'id': user.id,
          'name': user.name,
          'phone': user.phone,
          'email': user.email,
          'isVip': user.isVip,
          'isEmailVerified': user.isEmailVerified,
        };
      }
    }
    return {
      'id': '',
      'name': '',
      'phone': '',
      'email': '',
      'isVip': false,
      'isEmailVerified': false,
    };
  }

  List<String> getTerms() => const [];

  List<String> getPrivacyPolicies() => const [];

  String getAboutUs() => '';

  Future<String> fetchAboutUs() async {
    if (apiService == null) return '';
    final res = await apiService!.getRequest('${ApiConstants.contentEndpoint}/about_us');
    if (!res.isOk || res.hasError) {
      throw Exception('Failed to load About Us (${res.statusCode ?? 'network error'})');
    }
    final unwrapped = ApiService.unwrapData(res.body);
    if (unwrapped is Map && unwrapped['content'] != null) {
      return unwrapped['content'].toString();
    }
    return '';
  }

  Future<List<String>> fetchTerms() async {
    if (apiService == null) return const [];
    final res = await apiService!.getRequest('${ApiConstants.contentEndpoint}/terms');
    if (!res.isOk || res.hasError) {
      throw Exception('Failed to load Terms & Conditions (${res.statusCode ?? 'network error'})');
    }
    final unwrapped = ApiService.unwrapData(res.body);
    if (unwrapped is Map && unwrapped['content'] != null) {
      final text = unwrapped['content'].toString();
      return text
          .split(RegExp(r'\r?\n'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return const [];
  }

  Future<List<String>> fetchPrivacyPolicies() async {
    if (apiService == null) return const [];
    final res = await apiService!.getRequest('${ApiConstants.contentEndpoint}/privacy');
    if (!res.isOk || res.hasError) {
      throw Exception('Failed to load Privacy Policy (${res.statusCode ?? 'network error'})');
    }
    final unwrapped = ApiService.unwrapData(res.body);
    if (unwrapped is Map && unwrapped['content'] != null) {
      final text = unwrapped['content'].toString();
      return text
          .split(RegExp(r'\r?\n'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return const [];
  }

  Future<Map<String, dynamic>> fetchContent(String type) async {
    if (apiService == null) return {};
    final res = await apiService!.getRequest('${ApiConstants.contentEndpoint}/$type');
    if (!res.isOk || res.hasError) {
      throw Exception('Failed to load content (${res.statusCode ?? 'network error'})');
    }
    final unwrapped = ApiService.unwrapData(res.body);
    if (unwrapped is Map) {
      return Map<String, dynamic>.from(unwrapped);
    }
    return {};
  }
}
