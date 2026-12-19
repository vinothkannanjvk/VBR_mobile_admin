import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/routes/app_routes.dart';
import 'package:vbr/core/services/api_service.dart';
import 'package:vbr/core/services/push_notification_service.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/core/services/session_storage.dart';
import 'package:vbr/data/models/auth_model.dart';
import 'package:vbr/data/providers/app_provider.dart';

class _RecordingTokenApi implements IApiService {
  String? lastEndpoint;
  dynamic lastBody;

  @override
  Future<Response> getRequest(String endpoint, {Map<String, dynamic>? query}) async =>
      const Response(statusCode: 200, body: {});

  @override
  Future<Response> postRequest(String endpoint, dynamic data) async {
    lastEndpoint = endpoint;
    lastBody = data;
    return const Response(statusCode: 201, body: {'registered': true});
  }
}

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  group('PushNotificationService FCM Tests', () {
    test('deduplicates repeated foreground push messages with the same notificationId', () async {
      final shown = <Map<String, dynamic>>[];
      final service = PushNotificationService(
        trayNotifierOverride: ({required id, required title, required body, required payload}) async {
          shown.add({'id': id, 'title': title, 'body': body, 'payload': payload});
        },
      );

      final message = RemoteMessage(
        messageId: 'fcm-1',
        notification: const RemoteNotification(
          title: 'Mega 4D Draw',
          body: 'Focus number 8842 is live now!',
        ),
        data: const {
          'notificationId': 'notif-101',
          'route': '/notifications',
        },
      );

      await service.handleForegroundMessage(message);
      await service.handleForegroundMessage(message);

      expect(shown.length, 1);
      expect(shown.first['title'], 'Mega 4D Draw');
      expect(shown.first['body'], 'Focus number 8842 is live now!');
      final payload = jsonDecode(shown.first['payload'] as String) as Map<String, dynamic>;
      expect(payload['notificationId'], 'notif-101');
      expect(payload['route'], AppRoutes.notifications);
    });

    test('defers navigation when tapped from terminated state and consumes once after splash', () {
      final navigatedRoutes = <String>[];
      final service = PushNotificationService(
        navigatorOverride: navigatedRoutes.add,
      );

      final message = RemoteMessage(
        messageId: 'fcm-term-1',
        data: const {'notificationId': 'notif-202', 'route': '/notifications'},
      );

      service.handleRemoteMessageTap(message, fromTerminatedState: true);
      expect(navigatedRoutes, isEmpty);
      expect(service.hasPendingNotificationsNavigation, isTrue);

      expect(service.consumePendingNotificationsNavigation(), isTrue);
      expect(service.consumePendingNotificationsNavigation(), isFalse);
    });

    test('registers device token with lowercased country and userId from SessionService', () async {
      final api = _RecordingTokenApi();
      Get.put<IApiService>(api, permanent: true);

      final session = SessionService(storage: MemorySessionStorage());
      await session.saveSession(
        user: const UserModel(
          id: 'usr-99',
          name: 'Tester',
          email: 'tester@vbr.com',
          phone: '+60123456789',
        ),
        country: 'Malaysia',
        token: 'access-123',
      );
      Get.put<SessionService>(session, permanent: true);

      final service = PushNotificationService();
      final ok = await service.registerTokenWithBackend('fcm_device_token_xyz');

      expect(ok, isTrue);
      expect(api.lastEndpoint, '/notifications/device-token');
      expect(api.lastBody, {
        'token': 'fcm_device_token_xyz',
        'platform': 'android',
        'country': 'malaysia',
        'userId': 'usr-99',
      });
    });

    test('AppProvider.registerDeviceToken sends valid payload to /notifications/device-token', () async {
      final api = _RecordingTokenApi();
      final provider = AppProvider(apiService: api);

      final ok = await provider.registerDeviceToken(
        token: '  tok_abc  ',
        platform: 'android',
        country: 'Singapore',
        userId: 'u-1',
      );

      expect(ok, isTrue);
      expect(api.lastEndpoint, '/notifications/device-token');
      expect(api.lastBody, {
        'token': 'tok_abc',
        'platform': 'android',
        'country': 'singapore',
        'userId': 'u-1',
      });
    });

    test('tapping foreground or terminated push notification persists notificationId as read', () async {
      final storage = MemorySessionStorage();
      final session = SessionService(storage: storage);
      Get.put<SessionService>(session, permanent: true);

      final navigatedRoutes = <String>[];
      final service = PushNotificationService(
        navigatorOverride: navigatedRoutes.add,
      );

      // Foreground payload tap
      Get.routing.current = AppRoutes.selectCountry;
      service.handlePayloadTap(
        jsonEncode({'notificationId': 'push-fg-1', 'route': AppRoutes.notifications}),
      );
      expect(session.isNotificationRead('push-fg-1'), isTrue);
      expect(navigatedRoutes, [AppRoutes.notifications]);

      // Terminated remote message tap
      service.handleRemoteMessageTap(
        RemoteMessage(
          messageId: 'm-term',
          data: const {'notificationId': 'push-term-2', 'route': '/notifications'},
        ),
        fromTerminatedState: true,
      );
      expect(session.isNotificationRead('push-term-2'), isTrue);
      expect(service.hasPendingNotificationsNavigation, isTrue);

      // Allow unawaited async storage writes triggered by push tap handlers to flush
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      // Verify persisted across fresh SessionService restoreSession()
      final restartedSession = SessionService(storage: storage);
      await restartedSession.restoreSession();
      expect(restartedSession.isNotificationRead('push-fg-1'), isTrue);
      expect(restartedSession.isNotificationRead('push-term-2'), isTrue);
    });
  });
}
