import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/routes/app_routes.dart';
import 'package:vbr/core/services/api_service.dart';
import 'package:vbr/core/services/auth_service.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/core/services/session_storage.dart';
import 'package:vbr/data/models/auth_model.dart';
import 'package:vbr/data/providers/prediction_provider.dart';
import 'package:vbr/data/providers/results_provider.dart';
import 'package:vbr/data/repositories/auth_repository.dart';
import 'package:vbr/data/repositories/prediction_repository.dart';
import 'package:vbr/modules/auth/controllers/login_controller.dart';
import 'package:vbr/modules/auth/controllers/signup_controller.dart';
import 'package:vbr/modules/mpt/controllers/mpt_controller.dart';
import 'package:vbr/modules/pool/controllers/pool_controller.dart';

class MockBackendApiService implements IApiService {
  String? lastEndpoint;
  dynamic lastData;
  Response? mockResponse;
  Duration delay = Duration.zero;
  int callCount = 0;

  @override
  Future<Response> getRequest(String endpoint, {Map<String, dynamic>? query}) async {
    callCount++;
    lastEndpoint = endpoint;
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }
    return mockResponse ?? const Response(statusCode: 200, body: {});
  }

  @override
  Future<Response> postRequest(String endpoint, dynamic data) async {
    callCount++;
    lastEndpoint = endpoint;
    lastData = data;
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }
    return mockResponse ?? const Response(statusCode: 200, body: {});
  }
}

void main() {
  late MemorySessionStorage memoryStorage;
  late SessionService sessionService;
  late MockBackendApiService mockApi;
  late AuthRepository authRepository;
  late AuthService authService;

  setUp(() {
    Get.reset();
    Get.testMode = true;

    memoryStorage = MemorySessionStorage();
    sessionService = SessionService(storage: memoryStorage);
    Get.put<SessionService>(sessionService);

    mockApi = MockBackendApiService();
    Get.put<IApiService>(mockApi);

    authRepository = AuthRepository(apiService: mockApi);
    Get.put<IAuthRepository>(authRepository);

    authService = AuthService(
      repository: authRepository,
      sessionService: sessionService,
    );
    Get.put<AuthService>(authService);
  });

  tearDown(() {
    Get.reset();
  });

  group('1. Email-Based Login Validation & Duplicate Submission Prevention', () {
    test('Login validation enforces registered email format and password length (rejects mobile numbers)', () {
      final loginController = LoginController(
        authService: authService,
        sessionService: sessionService,
      );

      // Empty email
      expect(loginController.validateEmail(''), 'Please enter your email address');
      expect(loginController.validateEmail('   '), 'Please enter your email address');

      // Mobile numbers are rejected for email-based login
      expect(loginController.validateEmail('+91 98765 43210'), 'Please enter a valid email address');
      expect(loginController.validateEmail('0123456789'), 'Please enter a valid email address');

      // Invalid email syntax
      expect(loginController.validateEmail('invalid-email@'), 'Please enter a valid email address');
      expect(loginController.validateEmail('user@domain'), 'Please enter a valid email address');

      // Valid email syntax
      expect(loginController.validateEmail('user@domain.com'), isNull);

      // Password validation
      expect(loginController.validatePassword(''), 'Please enter your password');
      expect(loginController.validatePassword('12345'), 'Password must be at least 6 characters');
      expect(loginController.validatePassword('password123'), isNull);
    });

    test('Prevents duplicate login submissions while loading and automatically dismisses loader', () async {
      mockApi.delay = const Duration(milliseconds: 50);
      mockApi.mockResponse = const Response(
        statusCode: 401,
        body: {'success': false, 'message': 'Invalid email or password.'},
      );

      final loginController = LoginController(
        authService: authService,
        sessionService: sessionService,
      );
      loginController.emailController.text = 'user@vbr.com';
      loginController.passwordController.text = 'password123';

      // Trigger first login call and immediate duplicate tap
      final future1 = loginController.login();
      expect(loginController.isLoading.value, isTrue);
      await loginController.login(); // Duplicate click ignored
      await future1;

      expect(mockApi.callCount, 1);
      expect(loginController.isLoading.value, isFalse);
      expect(loginController.errorMessage.value, 'Invalid email or password.');
    });
  });

  group('2. Sign-Up Country Code Selector & Country-Specific Phone Validation', () {
    test('Only Malaysia (+60), Singapore (+65), and India (+91) are supported', () {
      final signupController = SignupController(authService: authService);
      final countries = signupController.availableCountries;

      expect(countries.length, 3);
      expect(countries[0].name, 'Malaysia');
      expect(countries[0].flag, '🇲🇾');
      expect(countries[0].dialCode, '+60');

      expect(countries[1].name, 'Singapore');
      expect(countries[1].flag, '🇸🇬');
      expect(countries[1].dialCode, '+65');

      expect(countries[2].name, 'India');
      expect(countries[2].flag, '🇮🇳');
      expect(countries[2].dialCode, '+91');
    });

    test('Validates mobile number according to selected country format', () {
      final signupController = SignupController(authService: authService);

      // Malaysia (+60): 9-10 digits starting with 1 (optional leading 0)
      signupController.setCountryCode(CountryDialCode.malaysia);
      expect(signupController.validatePhone('123456789'), isNull);
      expect(signupController.validatePhone('01123456789'), isNull);
      expect(signupController.validatePhone('9876543210'), isNotNull); // starts with 9 -> invalid for MY
      expect(signupController.validatePhone('12345'), isNotNull);

      // Singapore (+65): 8 digits starting with 8 or 9
      signupController.setCountryCode(CountryDialCode.singapore);
      expect(signupController.validatePhone('91234567'), isNull);
      expect(signupController.validatePhone('81234567'), isNull);
      expect(signupController.validatePhone('12345678'), isNotNull); // starts with 1 -> invalid for SG
      expect(signupController.validatePhone('9123456789'), isNotNull); // 10 digits -> invalid for SG

      // India (+91): 10 digits starting with 6-9
      signupController.setCountryCode(CountryDialCode.india);
      expect(signupController.validatePhone('9876543210'), isNull);
      expect(signupController.validatePhone('6123456789'), isNull);
      expect(signupController.validatePhone('1234567890'), isNotNull); // starts with 1 -> invalid for IN
      expect(signupController.validatePhone('98765432'), isNotNull); // 8 digits -> invalid for IN
    });

    test('Signup sends mobile number along with selected country code to registration API', () async {
      mockApi.mockResponse = const Response(
        statusCode: 200,
        body: {
          'success': true,
          'message': 'Account registered successfully',
          'user': {
            'userId': 'USR-2001',
            'userName': 'Alex Tan',
            'email': 'alex@vbr.com',
            'mobileNumber': '+65 91234567',
            'isEmailVerified': false,
          },
          'accessToken': 'vbr_token_123',
          'refreshToken': 'vbr_refresh_123',
        },
      );

      final signupController = SignupController(authService: authService);
      signupController.fullNameController.text = 'Alex Tan';
      signupController.emailController.text = 'alex@vbr.com';
      signupController.setCountryCode(CountryDialCode.singapore);
      signupController.phoneController.text = '91234567';
      signupController.passwordController.text = 'password123';
      signupController.confirmPasswordController.text = 'password123';
      signupController.agreeToTerms.value = true;

      await signupController.signup();

      expect(mockApi.lastEndpoint, '/auth/register');
      expect(mockApi.lastData['fullName'], 'Alex Tan');
      expect(mockApi.lastData['email'], 'alex@vbr.com');
      expect(mockApi.lastData['countryCode'], '+65');
      expect(mockApi.lastData['phone'], '+65 91234567');
      expect(mockApi.lastData['password'], 'password123');
      expect(signupController.isLoading.value, isFalse);
    });
  });

  group('3. Real Backend API Integration & Error Propagation', () {
    test('Backend API failure returns actual error message without dummy authentication fallback', () async {
      mockApi.mockResponse = const Response(
        statusCode: 401,
        body: {
          'success': false,
          'message': 'Invalid email or password. Please check your credentials.',
        },
      );

      final res = await authService.login(
        email: 'alex@vbr.com',
        password: 'wrong_password',
      );

      expect(res.success, isFalse);
      expect(res.message, 'Invalid email or password. Please check your credentials.');
      expect(sessionService.isLoggedIn.value, isFalse);
      expect(sessionService.currentUser.value, isNull);
    });

    test('Successful login saves tokens and user session securely', () async {
      mockApi.mockResponse = const Response(
        statusCode: 200,
        body: {
          'success': true,
          'message': 'Login successful',
          'user': {
            'userId': 'USR-2001',
            'userName': 'Alex Tan',
            'email': 'alex@vbr.com',
            'mobileNumber': '+60 129998888',
            'isEmailVerified': false,
          },
          'accessToken': 'vbr_access_999',
          'refreshToken': 'vbr_refresh_999',
        },
      );

      final res = await authService.login(
        email: 'alex@vbr.com',
        password: 'password123',
      );

      expect(res.success, isTrue);
      expect(sessionService.isLoggedIn.value, isTrue);
      expect(sessionService.currentUser.value?.id, 'USR-2001');
      expect(sessionService.accessToken.value, 'vbr_access_999');
      expect(sessionService.refreshToken.value, 'vbr_refresh_999');

      // Verify persistent storage holds session
      expect(await memoryStorage.read('isLoggedIn'), 'true');
      expect(await memoryStorage.read('token'), 'vbr_access_999');
      expect(await memoryStorage.read('refreshToken'), 'vbr_refresh_999');
    });
  });

  group('4. App Launch, Session Restoration & Token Expiry', () {
    test('Restores saved session on app startup', () async {
      await memoryStorage.write('isLoggedIn', 'true');
      await memoryStorage.write(
        'user',
        '{"id":"USR-3001","name":"David","email":"david@vbr.com","phone":"+91 9999988888","isEmailVerified":false}',
      );
      await memoryStorage.write('token', 'saved_access_token');
      await memoryStorage.write('refreshToken', 'saved_refresh_token');
      await memoryStorage.write('selectedCountry', 'malaysia');

      final newSession = SessionService(storage: memoryStorage);
      expect(newSession.isLoggedIn.value, isFalse);

      final restored = await newSession.restoreSession();
      expect(restored, isTrue);
      expect(newSession.isLoggedIn.value, isTrue);
      expect(newSession.currentUser.value?.id, 'USR-3001');
      expect(newSession.currentUser.value?.name, 'David');
      expect(newSession.selectedCountry.value, 'malaysia');
      expect(newSession.savedCountryRoute, AppRoutes.countryHome);
    });

    test('Token refresh updates access and refresh tokens on backend success', () async {
      await sessionService.saveSession(
        user: const UserModel(id: '1', name: 'User', email: 'u@v.com', phone: '+60 123456789'),
        token: 'old_access_token',
        refreshToken: 'valid_refresh_token',
      );

      mockApi.mockResponse = const Response(
        statusCode: 200,
        body: {
          'success': true,
          'message': 'Token refreshed successfully',
          'accessToken': 'new_access_token_456',
          'refreshToken': 'new_refresh_token_789',
          'user': {
            'userId': '1',
            'userName': 'User',
            'email': 'u@v.com',
            'mobileNumber': '+60 123456789',
            'isEmailVerified': true,
          },
        },
      );

      final refreshRes = await authService.refreshToken();
      expect(refreshRes.success, isTrue);
      expect(sessionService.accessToken.value, 'new_access_token_456');
      expect(sessionService.refreshToken.value, 'new_refresh_token_789');
      expect(sessionService.currentUser.value?.isEmailVerified, isTrue);
    });

    test('Token expiry clears session when refresh token is rejected', () async {
      await sessionService.saveSession(
        user: const UserModel(id: '1', name: 'User', email: 'u@v.com', phone: '+60 123456789'),
        token: 'old_access_token',
        refreshToken: 'expired_refresh_token',
      );

      mockApi.mockResponse = const Response(
        statusCode: 401,
        body: {
          'success': false,
          'message': 'Invalid or expired refresh token. Please login again.',
        },
      );

      final refreshRes = await authService.refreshToken();
      expect(refreshRes.success, isFalse);
      expect(sessionService.isLoggedIn.value, isFalse);
      expect(sessionService.currentUser.value, isNull);
    });
  });

  group('5. Loading State & No Static Data Guarantees Across Mobile Data Controllers', () {
    test('Providers return empty data rather than static dummy data when backend is empty', () {
      final predProvider = PredictionProvider();
      expect(predProvider.getMptPrediction().baseNumbers, isEmpty);
      expect(predProvider.getMptPrediction().numbers3D, isEmpty);
      expect(predProvider.getSingaporePoolPrediction().baseNumbers, isEmpty);
      expect(predProvider.getKeralaPrediction().baseNumbers, isEmpty);
      expect(predProvider.getVipNumbers(), isEmpty);

      final resultsProvider = ResultsProvider();
      expect(resultsProvider.getLatestResults(), isEmpty);
      expect(resultsProvider.getAllResults(), isEmpty);
      expect(resultsProvider.getWinningProofs(), isEmpty);
      expect(resultsProvider.getMonthlyFollowNumbers(), isEmpty);
    });

    test('MptController & PoolController manage loading state, prevent duplicate fetches, and surface errors cleanly', () async {
      mockApi.delay = const Duration(milliseconds: 40);
      mockApi.mockResponse = const Response(statusCode: 500, statusText: 'Server error');

      final predRepo = PredictionRepository(
        provider: PredictionProvider(apiService: mockApi),
      );
      final mptCtrl = MptController(repository: predRepo);
      mptCtrl.onInit();

      // Dismiss after failure
      await Future.delayed(const Duration(milliseconds: 100));
      expect(mptCtrl.isLoading.value, isFalse);
      expect(mptCtrl.errorMessage.value, isNotNull);

      // Duplicate refresh call ignored while loading
      mockApi.callCount = 0;
      final f1 = mptCtrl.refreshPrediction();
      expect(mptCtrl.isLoading.value, isTrue);
      await mptCtrl.refreshPrediction();
      await f1;
      expect(mockApi.callCount, 1);
      expect(mptCtrl.isLoading.value, isFalse);

      // PoolController also manages loading & error states cleanly
      final poolCtrl = PoolController(repository: predRepo);
      mockApi.callCount = 0;
      final f2 = poolCtrl.refreshPrediction();
      expect(poolCtrl.isLoading.value, isTrue);
      await poolCtrl.refreshPrediction();
      await f2;
      expect(mockApi.callCount, 1);
      expect(poolCtrl.isLoading.value, isFalse);
      expect(poolCtrl.errorMessage.value, isNotNull);
    });
  });

  group('6. Logout & Email Verification Flow', () {
    test('Logout clears all saved authentication data from session and storage', () async {
      await sessionService.saveSession(
        user: const UserModel(id: '1', name: 'User', email: 'u@v.com', phone: '+60 123456789'),
        token: 'test_token',
        refreshToken: 'test_refresh',
      );
      expect(sessionService.isLoggedIn.value, isTrue);

      await authService.logout();

      expect(sessionService.isLoggedIn.value, isFalse);
      expect(sessionService.currentUser.value, isNull);
      expect(sessionService.accessToken.value, isNull);
      expect(sessionService.refreshToken.value, isNull);
      expect(sessionService.selectedCountry.value, isNull);

      expect(await memoryStorage.read('isLoggedIn'), isNull);
      expect(await memoryStorage.read('token'), isNull);
    });

    test('Email format validation alone must not mark an email as verified', () {
      final user = UserModel.fromJson({
        'userId': 'USR-100',
        'email': 'valid.email@example.com',
      });
      expect(user.isEmailVerified, isFalse);
    });

    test('Email verification updates verified status through backend verification endpoint', () async {
      await sessionService.saveSession(
        user: const UserModel(
          id: 'USR-100',
          name: 'Verified User',
          email: 'valid.email@example.com',
          phone: '+60 123456789',
          isEmailVerified: false,
        ),
      );
      expect(sessionService.currentUser.value?.isEmailVerified, isFalse);

      mockApi.mockResponse = const Response(
        statusCode: 200,
        body: {
          'success': true,
          'message': 'Email verified successfully',
          'user': {
            'userId': 'USR-100',
            'userName': 'Verified User',
            'email': 'valid.email@example.com',
            'mobileNumber': '+60 123456789',
            'isEmailVerified': true,
          },
        },
      );

      final res = await authService.verifyEmail(email: 'valid.email@example.com', code: '123456');
      expect(res.success, isTrue);
      expect(mockApi.lastEndpoint, '/auth/verify-email');
      expect(sessionService.currentUser.value?.isEmailVerified, isTrue);
    });
  });
}
