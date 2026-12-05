import 'package:get/get.dart';
import '../constants/api_constants.dart';
import 'session_service.dart';

abstract class IApiService {
  Future<Response> getRequest(String endpoint, {Map<String, dynamic>? query});
  Future<Response> postRequest(String endpoint, dynamic data);
}

class ApiService extends GetConnect implements IApiService {
  /// Unwraps NestJS `TransformInterceptor` (`{ success, statusCode, data }`) envelopes
  /// while remaining compatible with flat JSON payloads.
  static dynamic unwrapData(dynamic body) {
    if (body is Map && body.containsKey('data') && body.containsKey('success')) {
      return body['data'];
    }
    return body;
  }

  /// Extracts a list from flat `List` responses, NestJS `TransformInterceptor` envelopes,
  /// or paginated `{ items: [...], meta: {...} }` payloads.
  static List<dynamic> unwrapList(dynamic body) {
    final inner = unwrapData(body);
    if (inner is List) return inner;
    if (inner is Map && inner['items'] is List) {
      return inner['items'] as List<dynamic>;
    }
    return const [];
  }

  /// Extracts a readable error message from NestJS or mock error responses.
  static String extractErrorMessage(
    dynamic body,
    String fallback, {
    int? statusCode,
    String? statusText,
  }) {
    if (body is Map) {
      final msg = body['message'];
      if (msg is List && msg.isNotEmpty) {
        return msg.map((e) => e.toString()).join(', ');
      }
      if (msg != null && msg.toString().trim().isNotEmpty) {
        final s = msg.toString();
        if (statusCode == 401 || s.toLowerCase() == 'unauthorized') {
          return 'Admin session expired or missing. Please sign in again.';
        }
        return s;
      }
    } else if (body is String && body.trim().isNotEmpty) {
      final trimmed = body.trim();
      if (!trimmed.startsWith('<')) return trimmed;
    }
    if (statusCode == 401) {
      return 'Admin session expired or missing. Please sign in again.';
    }
    if (statusText != null && statusText.trim().isNotEmpty) {
      return '$fallback: ${statusText.trim()}';
    }
    return fallback;
  }

  @override
  void onInit() {
    httpClient.baseUrl = ApiConstants.baseUrl;
    httpClient.timeout = const Duration(milliseconds: ApiConstants.connectTimeout);
    httpClient.addRequestModifier<dynamic>((request) {
      request.headers['Accept'] = 'application/json';
      request.headers['Cache-Control'] = 'no-cache';
      request.headers['Pragma'] = 'no-cache';
      if (Get.isRegistered<SessionService>()) {
        final token = Get.find<SessionService>().accessToken.value;
        if (token != null && token.isNotEmpty) {
          request.headers['Authorization'] = 'Bearer $token';
        }
      }
      return request;
    });
    super.onInit();
  }

  @override
  Future<Response> getRequest(String endpoint, {Map<String, dynamic>? query}) async {
    try {
      return await get(endpoint, query: query);
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }

  @override
  Future<Response> postRequest(String endpoint, dynamic data) async {
    try {
      return await post(endpoint, data);
    } catch (e) {
      return Response(statusCode: 500, statusText: e.toString());
    }
  }
}

