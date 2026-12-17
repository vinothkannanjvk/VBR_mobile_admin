import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/routes/app_pages.dart';
import 'package:vbr/app/routes/app_routes.dart';
import 'package:vbr/core/services/ad_service.dart';
import 'package:vbr/core/services/api_service.dart';
import 'package:vbr/core/services/auth_service.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/core/services/session_storage_io.dart';
import 'package:vbr/data/models/auth_model.dart';
import 'package:vbr/data/repositories/auth_repository.dart';
import 'package:vbr/modules/select_country/views/select_country_view.dart';

class _OfflineOrFailingApi implements IApiService {
  Response nextResponse;

  _OfflineOrFailingApi(this.nextResponse);

  @override
  Future<Response> getRequest(String endpoint, {Map<String, dynamic>? query}) async {
    return nextResponse;
  }

  @override
  Future<Response> postRequest(String endpoint, dynamic data) async {
    return nextResponse;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.vbr.app/session_storage');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    Get.reset();
  });

  group('Native Session Persistence & Kill/Reopen Auto-Login', () {
    test('NativeMethodChannelSessionStorage persists across simulated app kills via native storage', () async {
      final nativeBackingStore = <String, String>{};
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        final args = call.arguments as Map<dynamic, dynamic>?;
        switch (call.method) {
          case 'write':
            nativeBackingStore[args!['key'] as String] = args['value'] as String;
            return true;
          case 'read':
            return nativeBackingStore[args!['key'] as String];
          case 'delete':
            nativeBackingStore.remove(args!['key'] as String);
            return true;
          case 'clear':
            nativeBackingStore.clear();
            return true;
          default:
            return null;
        }
      });

      // 1. User logs in during first app run
      final storageRun1 = NativeMethodChannelSessionStorage();
      final sessionRun1 = SessionService(storage: storageRun1);
      await sessionRun1.saveSession(
        user: const UserModel(
          id: 'USR-42',
          name: 'Persistent User',
          email: 'persist@vbr.com',
          phone: '+60 123456789',
        ),
        country: 'malaysia',
        token: 'access_tok_1',
        refreshToken: 'refresh_tok_1',
      );

      expect(nativeBackingStore['isLoggedIn'], 'true');
      expect(nativeBackingStore['token'], 'access_tok_1');

      // 2. Simulate full app kill & fresh cold start with brand-new instances
      final storageRun2 = NativeMethodChannelSessionStorage();
      final sessionRun2 = SessionService(storage: storageRun2);
      expect(sessionRun2.isLoggedIn.value, isFalse);

      final restored = await sessionRun2.restoreSession();
      expect(restored, isTrue);
      expect(sessionRun2.isLoggedIn.value, isTrue);
      expect(sessionRun2.currentUser.value?.email, 'persist@vbr.com');
      expect(sessionRun2.accessToken.value, 'access_tok_1');
      expect(sessionRun2.refreshToken.value, 'refresh_tok_1');

      // 3. Explicit clear removes all persisted entries
      await sessionRun2.clearSession();
      expect(nativeBackingStore.isEmpty, isTrue);
      expect(await NativeMethodChannelSessionStorage().read('isLoggedIn'), isNull);
    });

    test('FileSessionStorage fallback persists to disk across instance recreation', () async {
      final tempDir = await Directory.systemTemp.createTemp('vbr_session_test_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final filePath = '${tempDir.path}/session.json';
      final session1 = SessionService(storage: FileSessionStorage(customFilePath: filePath));
      await session1.saveSession(
        user: const UserModel(id: 'USR-9', name: 'Disk User', email: 'disk@vbr.com', phone: '+65 98765432'),
        token: 'disk_acc',
        refreshToken: 'disk_ref',
      );

      final session2 = SessionService(storage: FileSessionStorage(customFilePath: filePath));
      final ok = await session2.restoreSession();
      expect(ok, isTrue);
      expect(session2.currentUser.value?.email, 'disk@vbr.com');

      await session2.clearSession();
      expect(File(filePath).existsSync(), isFalse);
    });

    test('Transient offline/5xx token refresh failure preserves session, 401 clears it', () async {
      Get.testMode = true;
      final session = SessionService(storage: FileSessionStorage(
        customFilePath: '${Directory.systemTemp.path}/vbr_offline_test.json',
      ));
      addTearDown(() => session.clearSession());

      await session.saveSession(
        user: const UserModel(id: 'USR-7', name: 'Offline User', email: 'off@vbr.com', phone: '+91 9000011111'),
        token: 'tok_a',
        refreshToken: 'ref_a',
      );

      // Network timeout / 503 during cold reopen should NOT log the user out
      final transientApi = _OfflineOrFailingApi(const Response(statusCode: 503, body: null));
      final repoTransient = AuthRepository(apiService: transientApi);
      final authTransient = AuthService(repository: repoTransient, sessionService: session);

      final res503 = await authTransient.refreshToken();
      expect(res503.success, isFalse);
      expect(res503.isUnauthorized, isFalse);
      expect(session.isLoggedIn.value, isTrue);
      expect(session.currentUser.value?.email, 'off@vbr.com');

      // Explicit 401 unauthorized MUST invalidate and clear session
      final unauthApi = _OfflineOrFailingApi(
        const Response(statusCode: 401, body: {'success': false, 'message': 'Expired'}),
      );
      final repoUnauth = AuthRepository(apiService: unauthApi);
      final authUnauth = AuthService(repository: repoUnauth, sessionService: session);

      final res401 = await authUnauth.refreshToken();
      expect(res401.success, isFalse);
      expect(res401.isUnauthorized, isTrue);
      expect(session.isLoggedIn.value, isFalse);
      expect(session.currentUser.value, isNull);
    });

    testWidgets('Reopening app with persisted session goes straight to SelectCountry without Login flash', (tester) async {
      Get.testMode = true;
      final nativeBackingStore = <String, String>{};
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
        final args = call.arguments as Map<dynamic, dynamic>?;
        switch (call.method) {
          case 'write':
            nativeBackingStore[args!['key'] as String] = args['value'] as String;
            return true;
          case 'read':
            return nativeBackingStore[args!['key'] as String];
          case 'delete':
            nativeBackingStore.remove(args!['key'] as String);
            return true;
          case 'clear':
            nativeBackingStore.clear();
            return true;
          default:
            return null;
        }
      });

      final storage1 = NativeMethodChannelSessionStorage();
      final session1 = SessionService(storage: storage1);
      await session1.saveSession(
        user: const UserModel(id: 'USR-55', name: 'Auto Login', email: 'auto@vbr.com', phone: '+60 111111111'),
        token: 'tok_live',
        refreshToken: 'ref_live',
      );

      // Reopen fresh SessionService with same persistent backing store (offline API simulated)
      final sessionReopened = SessionService(storage: NativeMethodChannelSessionStorage());
      await sessionReopened.restoreSession();

      Get.put<SessionService>(sessionReopened, permanent: true);
      Get.put<AdService>(AdService(), permanent: true);
      Get.put<IAdService>(Get.find<AdService>(), permanent: true);
      final api = _OfflineOrFailingApi(const Response(statusCode: 503, body: null));
      Get.put<IApiService>(api, permanent: true);
      final authRepo = AuthRepository(apiService: api);
      Get.put<IAuthRepository>(authRepo, permanent: true);
      Get.put<AuthService>(
        AuthService(repository: authRepo, sessionService: sessionReopened),
        permanent: true,
      );

      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: AppRoutes.splash,
          getPages: AppPages.routes,
        ),
      );

      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pumpAndSettle();

      expect(Get.currentRoute, AppRoutes.selectCountry);
      expect(find.byType(SelectCountryView), findsOneWidget);
      expect(sessionReopened.isLoggedIn.value, isTrue);
    });
  });
}
