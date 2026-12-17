import 'package:flutter/foundation.dart';

class ApiConstants {
  // Production Bluehost VPS backend (/vbr/api/) is enabled by default for mobile builds.
  // Override locally via `--dart-define=USE_PRODUCTION_API=false`
  // or `--dart-define=API_BASE_URL=https://hfa.ryr.mybluehost.me/vbr/api/`.
  static const bool useProductionApi = bool.fromEnvironment(
    'USE_PRODUCTION_API',
    defaultValue: true,
  );
  static const String apiBaseUrlOverride = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );
  static const String webBasePath = String.fromEnvironment(
    'WEB_BASE_PATH',
    defaultValue: '/vbr',
  );
  static const String sharedGatewayBase =
      'https://hfa.ryr.mybluehost.me/vbr';
  static const String apiBaseRoot = '$sharedGatewayBase/api/';
  static const String productionApiUrl = '${apiBaseRoot}v1';

  static String get normalizedWebBasePath {
    final trimmed = webBasePath.trim().replaceAll(RegExp(r'^/+|/+$'), '');
    return trimmed.isEmpty ? '' : '/$trimmed';
  }

  /// Normalizes an overridden API base URL to ensure there is no trailing slash
  /// and that the NestJS `/v1` route prefix is present when `/api` is supplied.
  static String normalizeBaseUrl(String rawUrl) {
    final trimmed = rawUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.isEmpty) return productionApiUrl;
    if (trimmed.endsWith('/api')) {
      return '$trimmed/v1';
    }
    return trimmed;
  }

  /// Ensures concatenated endpoint paths never introduce duplicate `/api/`,
  /// `/api/v1/`, or leading double slashes.
  static String normalizeEndpoint(String endpoint) {
    var clean = endpoint.trim();
    if (clean.isEmpty) return '/';
    if (clean.startsWith('http://') || clean.startsWith('https://')) {
      return clean;
    }
    clean = clean.replaceFirst(RegExp(r'^/+'), '');
    clean = clean.replaceFirst(RegExp(r'^api(?:/v1)?(?:/|$)'), '');
    clean = clean.replaceFirst(RegExp(r'^/+'), '');
    return clean.isEmpty ? '/' : '/$clean';
  }

  // Active API base URL
  static String get baseUrl {
    if (apiBaseUrlOverride.trim().isNotEmpty) {
      return normalizeBaseUrl(apiBaseUrlOverride);
    }
    if (kIsWeb && useProductionApi) {
      final uri = Uri.base;
      if ((uri.scheme == 'http' || uri.scheme == 'https') && uri.host.isNotEmpty) {
        final isLocalHost = uri.host == 'localhost' || uri.host == '127.0.0.1';
        if (!isLocalHost) {
          final portSuffix = uri.hasPort ? ':${uri.port}' : '';
          return '${uri.scheme}://${uri.host}$portSuffix$normalizedWebBasePath/api/v1';
        }
      }
    }
    if (useProductionApi) {
      return productionApiUrl;
    }
    if (kIsWeb) {
      return 'http://localhost:4000/api/v1';
    }
    // Android emulator accesses host machine loopback via 10.0.2.2
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:4000/api/v1';
    }
    return 'http://localhost:4000/api/v1';
  }

  static const String predictionsEndpoint = '/predictions';
  static const String resultsEndpoint = '/results';
  static const String vipNumbersEndpoint = '/vip';
  static const String monthlyFollowEndpoint = '/monthly-follow';
  static const String notificationsEndpoint = '/notifications';
  static const String contentEndpoint = '/content';
  static const String uploadEndpoint = '/upload';

  // Admin Endpoints
  static const String adminDashboardEndpoint = '/admin/dashboard';
  static const String adminVipEndpoint = '/admin/vip';
  static const String adminResultsEndpoint = '/admin/results';
  static const String adminResultsProofEndpoint = '/admin/results/proofs';
  static const String adminNotificationsEndpoint = '/admin/notifications';
  static const String adminContentEndpoint = '/admin/content';
  static const String adminSettingsEndpoint = '/admin/settings';
  static const String adminPredictionsEndpoint = '/admin/predictions';
  static const String adminRolesEndpoint = '/admin/roles';
  static const String adminUploadEndpoint = '/admin/uploads';
  static const String adminMonthlyFollowEndpoint = '/admin/monthly-follow';
  static const String adminMonthlyFollowImagesEndpoint = '/admin/monthly-follow/images';

  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;

  /// Resolves an image path or URL for cross-platform network access against
  /// the active VPS gateway (`https://hfa.ryr.mybluehost.me/vbr/uploads/...`).
  static String resolveImageUrl(String? url) {
    if (url == null || url.trim().isEmpty) return '';
    final clean = url.trim();
    if (clean.startsWith('assets/')) return clean;

    final String hostBase;
    if (useProductionApi || apiBaseUrlOverride.trim().isNotEmpty) {
      hostBase = baseUrl.replaceFirst(RegExp(r'/api(?:/v1)?/?$'), '');
    } else {
      hostBase = (defaultTargetPlatform == TargetPlatform.android && !kIsWeb)
          ? 'http://10.0.2.2:4000'
          : 'http://localhost:4000';
    }

    if (clean.startsWith('/uploads/')) {
      return '$hostBase$clean';
    }
    if (clean.startsWith('uploads/')) {
      return '$hostBase/$clean';
    }

    final parsed = Uri.tryParse(clean);
    if (parsed != null && (parsed.scheme == 'http' || parsed.scheme == 'https')) {
      final path = parsed.path;
      final isLegacyOrigin = parsed.host == 'localhost' ||
          parsed.host == '127.0.0.1' ||
          parsed.host == '10.0.2.2' ||
          parsed.host.endsWith('.azurecontainerapps.io') ||
          parsed.host.endsWith('.azurewebsites.net');
      if (isLegacyOrigin && path.contains('/uploads/')) {
        final uploadsIdx = path.indexOf('/uploads/');
        final uploadPath = path.substring(uploadsIdx);
        final querySuffix = parsed.hasQuery ? '?${parsed.query}' : '';
        return '$hostBase$uploadPath$querySuffix';
      }
    }

    return clean;
  }
}
