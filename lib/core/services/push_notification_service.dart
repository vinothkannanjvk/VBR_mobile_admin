import 'dart:async';
import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import '../../app/routes/app_routes.dart';
import '../../data/providers/app_provider.dart';
import '../../modules/notifications/controllers/notifications_controller.dart';
import 'api_service.dart';
import 'session_service.dart';

/// Top-level entry point invoked by Firebase Messaging when a push arrives
/// while the Android app is in background or terminated state.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (e) {
    debugPrint('[PushNotificationService] Background Firebase init error: $e');
  }
}

typedef NotificationNavigator = void Function(String route);
typedef TrayNotifier = Future<void> Function({
  required int id,
  required String title,
  required String body,
  required String payload,
});
typedef TokenRegistrar = Future<bool> Function({
  required String token,
  required String platform,
  String? country,
  String? userId,
});

/// Manages Firebase Cloud Messaging (FCM), Android notification permissions,
/// foreground notification tray display, deduplication, and tap navigation.
class PushNotificationService extends GetxService {
  static const String channelId = 'vbr_push_notifications';
  static const String channelName = 'VBR Predictions & Alerts';
  static const String channelDescription =
      'Push notifications for 3D & 4D predictions, VIP alerts, and updates.';
  static const int _maxTrackedKeys = 100;

  final NotificationNavigator? navigatorOverride;
  final TrayNotifier? trayNotifierOverride;
  final TokenRegistrar? tokenRegistrarOverride;

  PushNotificationService({
    this.navigatorOverride,
    this.trayNotifierOverride,
    this.tokenRegistrarOverride,
  });

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _pendingNotificationsNavigation = false;
  String? _currentToken;
  final List<String> _recentNotificationKeys = <String>[];
  final Set<String> _recentKeySet = <String>{};

  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onOpenedAppSub;
  StreamSubscription<String>? _onTokenRefreshSub;

  bool get isInitialized => _initialized;
  bool get hasPendingNotificationsNavigation => _pendingNotificationsNavigation;
  String? get currentToken => _currentToken;

  bool get _isSupportedAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> initialize() async {
    if (_initialized || kIsWeb || Get.testMode || !_isSupportedAndroid) {
      return;
    }

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      await _initializeLocalNotifications();
      await _requestNotificationPermissions();

      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      _onMessageSub = FirebaseMessaging.onMessage.listen(handleForegroundMessage);
      _onOpenedAppSub =
          FirebaseMessaging.onMessageOpenedApp.listen(handleRemoteMessageTap);

      final initialMessage =
          await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
        handleRemoteMessageTap(initialMessage, fromTerminatedState: true);
      }

      _onTokenRefreshSub =
          FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
        _currentToken = newToken;
        unawaited(registerTokenWithBackend(newToken));
      });

      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        _currentToken = token;
        unawaited(registerTokenWithBackend(token));
      }

      _initialized = true;
      debugPrint('[PushNotificationService] FCM initialized successfully.');
    } catch (e) {
      debugPrint('[PushNotificationService] Initialization failed: $e');
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        handlePayloadTap(response.payload);
      },
    );

    final androidPlugin =
        _localNotifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          channelId,
          channelName,
          description: channelDescription,
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ),
      );
    }
  }

  Future<void> _requestNotificationPermissions() async {
    try {
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      debugPrint(
        '[PushNotificationService] FCM authorizationStatus: ${settings.authorizationStatus}',
      );

      final androidPlugin =
          _localNotifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('[PushNotificationService] Permission request error: $e');
    }
  }

  /// Extracts a stable deduplication key so the same notification is never shown twice.
  static String buildDeduplicationKey({
    String? notificationId,
    String? messageId,
    String? title,
    String? body,
  }) {
    final cleanNotifId = notificationId?.trim() ?? '';
    if (cleanNotifId.isNotEmpty) return 'notif:$cleanNotifId';

    final cleanMsgId = messageId?.trim() ?? '';
    if (cleanMsgId.isNotEmpty) return 'msg:$cleanMsgId';

    return 'text:${(title ?? '').trim()}|${(body ?? '').trim()}';
  }

  bool markKeyIfNew(String key) {
    if (_recentKeySet.contains(key)) {
      return false;
    }
    _recentKeySet.add(key);
    _recentNotificationKeys.add(key);
    if (_recentNotificationKeys.length > _maxTrackedKeys) {
      final oldest = _recentNotificationKeys.removeAt(0);
      _recentKeySet.remove(oldest);
    }
    return true;
  }

  Future<void> handleForegroundMessage(RemoteMessage message) async {
    final title = (message.notification?.title ??
            message.data['title']?.toString() ??
            'VBR Notification')
        .trim();
    final body = (message.notification?.body ??
            message.data['message']?.toString() ??
            message.data['body']?.toString() ??
            '')
        .trim();

    if (title.isEmpty && body.isEmpty) return;

    final dedupKey = buildDeduplicationKey(
      notificationId: message.data['notificationId']?.toString(),
      messageId: message.messageId,
      title: title,
      body: body,
    );

    if (!markKeyIfNew(dedupKey)) {
      debugPrint('[PushNotificationService] Duplicate foreground message skipped ($dedupKey).');
      return;
    }

    await _showTrayNotification(
      id: dedupKey.hashCode & 0x7fffffff,
      title: title,
      body: body,
      payload: jsonEncode({
        'notificationId': message.data['notificationId']?.toString() ?? '',
        'route': AppRoutes.notifications,
      }),
    );

    _refreshInAppNotifications();
  }

  Future<void> _showTrayNotification({
    required int id,
    required String title,
    required String body,
    required String payload,
  }) async {
    if (trayNotifierOverride != null) {
      await trayNotifierOverride!(
        id: id,
        title: title,
        body: body,
        payload: payload,
      );
      return;
    }
    try {
      const androidDetails = AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        icon: '@mipmap/ic_launcher',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      );
      const details = NotificationDetails(android: androidDetails);

      await _localNotifications.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: details,
        payload: payload,
      );
    } catch (e) {
      debugPrint('[PushNotificationService] Failed to show local notification: $e');
    }
  }

  void handleRemoteMessageTap(
    RemoteMessage message, {
    bool fromTerminatedState = false,
  }) {
    final notificationId =
        message.data['notificationId']?.toString().trim() ?? '';
    _markNotificationTappedRead(notificationId);
    final targetRoute = _resolveRouteFromData(message.data);
    _navigateOrDefer(targetRoute, forceDefer: fromTerminatedState);
  }

  void handlePayloadTap(String? payload) {
    String targetRoute = AppRoutes.notifications;
    String notificationId = '';
    if (payload != null && payload.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(payload);
        if (decoded is Map) {
          notificationId =
              decoded['notificationId']?.toString().trim() ?? '';
          targetRoute = _resolveRouteFromData(decoded);
        }
      } catch (_) {}
    }
    _markNotificationTappedRead(notificationId);
    _navigateOrDefer(targetRoute);
  }

  void _markNotificationTappedRead(String notificationId) {
    final cleanId = notificationId.trim();
    if (cleanId.isEmpty) return;

    if (Get.isRegistered<SessionService>()) {
      unawaited(Get.find<SessionService>().markNotificationRead(cleanId));
    }
    if (Get.isRegistered<NotificationsController>()) {
      unawaited(Get.find<NotificationsController>().markAsRead(cleanId));
    } else if (Get.isRegistered<IApiService>()) {
      final provider = AppProvider(apiService: Get.find<IApiService>());
      unawaited(provider.markNotificationAsRead(cleanId));
    }
  }

  String _resolveRouteFromData(Map data) {
    final rawRoute = data['route']?.toString().trim() ?? '';
    if (rawRoute == AppRoutes.notifications) {
      return AppRoutes.notifications;
    }
    return AppRoutes.notifications;
  }

  void _navigateOrDefer(String targetRoute, {bool forceDefer = false}) {
    _refreshInAppNotifications();

    if (forceDefer ||
        Get.currentRoute.isEmpty ||
        Get.currentRoute == AppRoutes.splash) {
      _pendingNotificationsNavigation = true;
      return;
    }

    if (Get.currentRoute == targetRoute) {
      return;
    }

    _pendingNotificationsNavigation = false;
    if (navigatorOverride != null) {
      navigatorOverride!(targetRoute);
    } else {
      Get.toNamed(targetRoute);
    }
  }

  /// Consumes a pending notification tap recorded during cold start on splash.
  bool consumePendingNotificationsNavigation() {
    if (!_pendingNotificationsNavigation) return false;
    _pendingNotificationsNavigation = false;
    return true;
  }

  void _refreshInAppNotifications() {
    if (Get.isRegistered<NotificationsController>()) {
      Get.find<NotificationsController>()
          .refreshNotifications(showPushAlert: false);
    }
  }

  Future<bool> registerTokenWithBackend(String token) async {
    final cleanToken = token.trim();
    if (cleanToken.isEmpty) return false;

    String? country;
    String? userId;
    if (Get.isRegistered<SessionService>()) {
      final session = Get.find<SessionService>();
      country = session.selectedCountry.value;
      userId = session.currentUser.value?.id;
    }

    if (tokenRegistrarOverride != null) {
      return tokenRegistrarOverride!(
        token: cleanToken,
        platform: 'android',
        country: country,
        userId: userId,
      );
    }

    if (!Get.isRegistered<IApiService>()) {
      return false;
    }

    final provider = AppProvider(apiService: Get.find<IApiService>());
    final ok = await provider.registerDeviceToken(
      token: cleanToken,
      platform: 'android',
      country: country,
      userId: userId,
    );
    debugPrint(
      '[PushNotificationService] Backend token sync ${ok ? 'succeeded' : 'failed'} (country=$country).',
    );
    return ok;
  }

  Future<void> syncCurrentToken() async {
    if (_currentToken != null && _currentToken!.isNotEmpty) {
      await registerTokenWithBackend(_currentToken!);
      return;
    }
    if (!_initialized || kIsWeb || Get.testMode || !_isSupportedAndroid) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        _currentToken = token;
        await registerTokenWithBackend(token);
      }
    } catch (_) {}
  }

  @override
  void onClose() {
    _onMessageSub?.cancel();
    _onOpenedAppSub?.cancel();
    _onTokenRefreshSub?.cancel();
    super.onClose();
  }
}
