import 'package:flutter/foundation.dart';

class ApiConstants {
  // Production Azure backend is enabled by default for mobile builds.
  // Override locally via `--dart-define=USE_PRODUCTION_AZURE=false`
  // or `--dart-define=API_BASE_URL=http://.../api/v1`.
  static const bool useProductionAzure = bool.fromEnvironment(
    'USE_PRODUCTION_AZURE',
    defaultValue: true,
  );
  static const String apiBaseUrlOverride = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );
  static const String sharedGatewayBase =
      'https://vbr-api.gentlerock-8d88694a.centralindia.azurecontainerapps.io';
  static const String azureProductionUrl =
      '$sharedGatewayBase/api/v1';

  // Active API base URL (Active on port 4000 in local dev)
  static String get baseUrl {
    if (apiBaseUrlOverride.isNotEmpty) {
      return apiBaseUrlOverride;
    }
    if (useProductionAzure) {
      return azureProductionUrl;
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

  /// Resolves an image path or URL for cross-platform network access (e.g. Android emulator loopback).
  static String resolveImageUrl(String? url) {
    if (url == null || url.trim().isEmpty) return '';
    final clean = url.trim();
    if (clean.startsWith('assets/')) return clean;

    final String hostBase;
    if (useProductionAzure || apiBaseUrlOverride.isNotEmpty) {
      hostBase = baseUrl.replaceFirst(RegExp(r'/api/v1/?$'), '');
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
    if (defaultTargetPlatform == TargetPlatform.android && !kIsWeb) {
      if (clean.contains('localhost:4000')) {
        return clean.replaceAll('localhost:4000', '10.0.2.2:4000');
      }
      if (clean.contains('127.0.0.1:4000')) {
        return clean.replaceAll('127.0.0.1:4000', '10.0.2.2:4000');
      }
    }
    return clean;
  }
}

