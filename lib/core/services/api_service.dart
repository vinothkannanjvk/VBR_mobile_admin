import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../constants/api_constants.dart';
import 'session_service.dart';

abstract class IApiService {
  Future<Response> getRequest(String endpoint, {Map<String, dynamic>? query});
  Future<Response> postRequest(String endpoint, dynamic data);
}

class ApiService extends GetConnect with GetxServiceMixin implements IApiService {
  ApiService()
      : super(
          timeout: const Duration(milliseconds: ApiConstants.connectTimeout),
          userAgent: 'VBR-Mobile-Flutter/1.0',
          sendUserAgent: true,
        );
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

  /// Classifies low-level HTTP / TLS / timeout failures into actionable messages.
  static String classifyConnectionError(
    Response? res, {
    String fallback =
        'Unable to connect to server. Please check your internet connection and try again.',
  }) {
    final statusCode = res?.statusCode;
    final statusText = (res?.statusText ?? '').trim();
    final lower = statusText.toLowerCase();

    if (statusCode == null) {
      if (lower.contains('certificate_verify_failed') ||
          lower.contains('handshakeexception')) {
        if (lower.contains('not yet valid') || lower.contains('expired')) {
          return 'Secure SSL connection failed. Please verify your device date and time are set automatically and try again.';
        }
        return 'Unable to establish a secure HTTPS connection to the server. Please try again.';
      }
      if (lower.contains('timeoutexception') || lower.contains('timed out')) {
        return 'Connection timed out while contacting the server. Please check your internet connection and try again.';
      }
      return fallback;
    }

    if (statusCode >= 500 && res?.body == null) {
      return 'Server is temporarily unavailable (HTTP $statusCode). Please try again shortly.';
    }

    return fallback;
  }

  bool _configured = false;

  void _ensureConfigured() {
    if (_configured) return;
    _configured = true;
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
  }

  @override
  void onInit() {
    _ensureConfigured();
    super.onInit();
  }

  bool _shouldRetryKeepAliveDrop(Response res) {
    if (res.statusCode != null) return false;
    final lower = (res.statusText ?? '').toLowerCase();
    return lower.contains('connection closed before full header was received') ||
        lower.contains('broken pipe');
  }

  Future<Response> _executeRequest(
    String method,
    String endpoint,
    Future<Response> Function(String normalized) sendCall,
  ) async {
    _ensureConfigured();
    final normalized = ApiConstants.normalizeEndpoint(endpoint);
    try {
      var res = await sendCall(normalized);
      if (_shouldRetryKeepAliveDrop(res)) {
        debugPrint('[ApiService] $method ${httpClient.baseUrl}$normalized dropped on keep-alive; retrying once.');
        res = await sendCall(normalized);
      }
      if (res.statusCode == null || res.statusCode! >= 400) {
        debugPrint('[ApiService] $method ${httpClient.baseUrl}$normalized -> status=${res.statusCode}, statusText=${res.statusText}');
      }
      return res;
    } catch (e) {
      debugPrint('[ApiService] $method ${httpClient.baseUrl}$normalized exception: $e');
      return Response(statusCode: null, statusText: e.toString());
    }
  }

  @override
  Future<Response> getRequest(String endpoint, {Map<String, dynamic>? query}) {
    return _executeRequest('GET', endpoint, (normalized) => get(normalized, query: query));
  }

  @override
  Future<Response> postRequest(String endpoint, dynamic data) {
    return _executeRequest('POST', endpoint, (normalized) => post(normalized, data));
  }
}

