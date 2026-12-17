import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/routes/app_pages.dart';
import 'package:vbr/app/routes/app_routes.dart';
import 'package:vbr/core/services/ad_service.dart';
import 'package:vbr/core/services/api_service.dart';
import 'package:vbr/core/services/auth_service.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/core/services/session_storage.dart';
import 'package:vbr/data/models/auth_model.dart';
import 'package:vbr/data/providers/app_provider.dart';
import 'package:vbr/data/providers/prediction_provider.dart';
import 'package:vbr/data/providers/results_provider.dart';
import 'package:vbr/data/repositories/app_repository.dart';
import 'package:vbr/data/repositories/auth_repository.dart';
import 'package:vbr/data/repositories/prediction_repository.dart';
import 'package:vbr/data/repositories/results_repository.dart';
import 'package:vbr/modules/auth/views/login_view.dart';
import 'package:vbr/modules/country_home/views/country_home_view.dart';
import 'package:vbr/modules/select_country/views/select_country_view.dart';
import 'package:vbr/modules/welcome/views/welcome_view.dart';

class _TestAuthBackendApi implements IApiService {
  final Map<String, Map<String, dynamic>> _usersByEmail = {};
  int _counter = 1000;

  @override
  Future<Response> getRequest(String endpoint, {Map<String, dynamic>? query}) async {
    return const Response(statusCode: 200, body: {});
  }

  @override
  Future<Response> postRequest(String endpoint, dynamic data) async {
    final map = data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};

    if (endpoint == '/auth/register') {
      final email = (map['email'] ?? '').toString().trim().toLowerCase();
      if (_usersByEmail.containsKey(email)) {
        return const Response(
          statusCode: 409,
          body: {'success': false, 'message': 'An account with this email already exists.'},
        );
      }
      _counter++;
      final user = {
        'userId': 'USR-$_counter',
        'userName': map['fullName'] ?? 'VBR User',
        'email': email,
        'mobileNumber': map['phone'] ?? '',
        'password': map['password'] ?? '',
        'isEmailVerified': false,
        'accountStatus': 'Active',
      };
      _usersByEmail[email] = user;
      return Response(
        statusCode: 200,
        body: {
          'success': true,
          'message': 'Account registered successfully',
          'user': user,
          'accessToken': 'test_access_token_$_counter',
          'refreshToken': 'test_refresh_token_$_counter',
        },
      );
    }

    if (endpoint == '/auth/login') {
      final email = (map['email'] ?? '').toString().trim().toLowerCase();
      final password = (map['password'] ?? '').toString();
      final user = _usersByEmail[email];
      if (user == null || user['password'] != password) {
        return const Response(
          statusCode: 401,
          body: {'success': false, 'message': 'Invalid email or password. Please check your credentials.'},
        );
      }
      return Response(
        statusCode: 200,
        body: {
          'success': true,
          'message': 'Login successful',
          'user': user,
          'accessToken': 'test_access_token_login',
          'refreshToken': 'test_refresh_token_login',
        },
      );
    }

    if (endpoint == '/auth/forgot-password') {
      final email = (map['email'] ?? map['identifier'] ?? '').toString().trim().toLowerCase();
      return Response(
        statusCode: 200,
        body: {'success': true, 'message': 'Password reset link sent successfully to $email'},
      );
    }

    if (endpoint == '/auth/logout') {
      return const Response(statusCode: 200, body: {'success': true});
    }

    return const Response(statusCode: 200, body: {'success': true});
  }
}

void main() {
  late _TestAuthBackendApi testBackend;
  late AuthRepository testAuthRepo;

  setUp(() async {
    Get.reset();
    Get.testMode = true;

    testBackend = _TestAuthBackendApi();
    Get.put<IApiService>(testBackend, permanent: true);
    final sessionService = SessionService(storage: MemorySessionStorage());
    Get.put<SessionService>(sessionService, permanent: true);

    final adService = AdService();
    Get.put<AdService>(adService, permanent: true);
    Get.put<IAdService>(adService, permanent: true);

    Get.put<PredictionRepository>(
      PredictionRepository(provider: PredictionProvider(apiService: testBackend)),
      permanent: true,
    );
    Get.put<ResultsRepository>(
      ResultsRepository(provider: ResultsProvider(apiService: testBackend)),
      permanent: true,
    );
    Get.put<AppRepository>(
      AppRepository(provider: AppProvider(apiService: testBackend)),
      permanent: true,
    );

    testAuthRepo = AuthRepository(apiService: testBackend);
    Get.put<IAuthRepository>(testAuthRepo, permanent: true);
    Get.put<AuthRepository>(testAuthRepo, permanent: true);
    Get.put<AuthService>(
      AuthService(
        repository: testAuthRepo,
        sessionService: sessionService,
      ),
      permanent: true,
    );

    // Pre-register valid test users on the mock backend
    await testAuthRepo.register(
      fullName: 'Test User',
      email: 'test@example.com',
      phone: '+60 123456789',
      countryCode: '+60',
      password: 'password123',
    );
    await testAuthRepo.register(
      fullName: 'VIP Analyst',
      email: 'vip@vbranalyst.com',
      phone: '+65 91234567',
      countryCode: '+65',
      password: 'password123',
    );
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('Welcome Screen LET\'S GO! button opens Disclaimer popup before navigating to Login Screen', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: AppRoutes.welcome,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();

    // Find and tap LET'S GO! button
    final letsGoBtn = find.text("LET'S GO! >>");
    expect(letsGoBtn, findsOneWidget);

    await tester.tap(letsGoBtn);
    await tester.pumpAndSettle();

    // Verify Disclaimer popup is displayed
    expect(find.text('DISCLAIMER'), findsOneWidget);
    expect(find.textContaining('(18+)'), findsOneWidget);
    expect(find.text('I Agree & Continue'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    // Test Cancel button: closes dialog and stays on Welcome screen
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('DISCLAIMER'), findsNothing);
    expect(Get.currentRoute, AppRoutes.welcome);

    // Tap LET'S GO! again
    await tester.tap(letsGoBtn);
    await tester.pumpAndSettle();
    expect(find.text('DISCLAIMER'), findsOneWidget);

    // Tap "I Agree & Continue" button: proceeds to Login
    await tester.tap(find.text('I Agree & Continue'));
    await tester.pumpAndSettle();

    // Verify we navigated to Login screen
    expect(Get.currentRoute, AppRoutes.login);
    expect(find.byType(LoginView), findsOneWidget);
  });

  testWidgets('Login Screen UI elements and email-based validations work correctly', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: AppRoutes.login,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();

    // Check UI elements
    expect(find.text('Login'), findsWidgets);
    expect(find.text('Welcome back! Please login with your registered email'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);

    // Tap login button without inputs -> triggers validation error
    final buttonToTap = find.text('Login').last;
    await tester.tap(buttonToTap);
    await tester.pumpAndSettle();

    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    // Enter mobile number instead of email -> rejected!
    final emailField = find.widgetWithText(TextFormField, 'Email Address');
    await tester.enterText(emailField, '+91 9876543210');
    await tester.tap(buttonToTap);
    await tester.pumpAndSettle();
    expect(find.text('Please enter a valid email address'), findsOneWidget);

    // Enter invalid email syntax
    await tester.enterText(emailField, 'invalid-email@');
    await tester.tap(buttonToTap);
    await tester.pumpAndSettle();
    expect(find.text('Please enter a valid email address'), findsOneWidget);

    // Enter short password
    final passwordField = find.widgetWithText(TextFormField, 'Password');
    await tester.enterText(emailField, 'test@example.com');
    await tester.enterText(passwordField, '123');
    await tester.tap(buttonToTap);
    await tester.pumpAndSettle();
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);

    // Enter wrong password -> shows backend error without logging in
    await tester.enterText(passwordField, 'wrongpass');
    await tester.tap(buttonToTap);
    await tester.pumpAndSettle();
    expect(find.text('Invalid email or password. Please check your credentials.'), findsOneWidget);
    expect(Get.currentRoute, AppRoutes.login);

    // Enter valid credentials and login
    await tester.enterText(passwordField, 'password123');
    await tester.tap(buttonToTap);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();

    // Should navigate to SelectCountryView because no country was selected
    expect(Get.currentRoute, AppRoutes.selectCountry);
    expect(find.byType(SelectCountryView), findsOneWidget);
  });

  testWidgets('Login directly navigates to saved country if already selected', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    // Pre-save country selection
    final sessionService = Get.find<SessionService>();
    sessionService.updateSelectedCountry('malaysia');

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: AppRoutes.login,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();

    final emailField = find.widgetWithText(TextFormField, 'Email Address');
    final passwordField = find.widgetWithText(TextFormField, 'Password');
    await tester.enterText(emailField, 'vip@vbranalyst.com');
    await tester.enterText(passwordField, 'password123');

    final loginButtonFinder = find.text('Login').last;
    await tester.tap(loginButtonFinder);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();

    // Directly navigated to CountryHomeView!
    expect(Get.currentRoute, AppRoutes.countryHome);
    expect(find.byType(CountryHomeView), findsOneWidget);
  });

  testWidgets('Sign Up Screen validates fields, shows only 3 country codes, and navigates to Login on success', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: AppRoutes.signup,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();

    // Check UI elements
    expect(find.text('Sign Up'), findsWidgets);
    expect(find.text('Create a new account to get started'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Mobile Number'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
    expect(find.byType(Checkbox), findsOneWidget);
    expect(find.byKey(const Key('signup_country_code_dropdown')), findsOneWidget);

    // Open Country Code popup and confirm ONLY Malaysia (+60), Singapore (+65), India (+91) exist
    await tester.tap(find.byKey(const Key('signup_country_code_dropdown')));
    await tester.pumpAndSettle();

    expect(find.text('Malaysia (+60)'), findsOneWidget);
    expect(find.text('Singapore (+65)'), findsOneWidget);
    expect(find.text('India (+91)'), findsOneWidget);

    // Select India (+91)
    await tester.tap(find.text('India (+91)').last);
    await tester.pumpAndSettle();

    // Tap Sign Up without filling
    final signupBtn = find.text('Sign Up').last;
    await tester.tap(signupBtn);
    await tester.pumpAndSettle();

    expect(find.text('Please enter your full name'), findsOneWidget);
    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please enter your mobile number'), findsOneWidget);
    expect(find.text('Please enter a password'), findsOneWidget);

    // Fill valid India mobile number
    await tester.enterText(find.widgetWithText(TextFormField, 'Full Name'), 'John Doe');
    await tester.enterText(find.widgetWithText(TextFormField, 'Email Address'), 'john@example.com');
    await tester.enterText(find.widgetWithText(TextFormField, 'Mobile Number'), '9876500000');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'mypassword');
    await tester.enterText(find.widgetWithText(TextFormField, 'Confirm Password'), 'different');

    // Password mismatch check
    await tester.tap(signupBtn);
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match'), findsOneWidget);

    // Fix password match
    await tester.enterText(find.widgetWithText(TextFormField, 'Confirm Password'), 'mypassword');

    // Checkbox not checked yet
    await tester.tap(signupBtn);
    await tester.pumpAndSettle();
    expect(find.text('Please agree to the Terms and Conditions and Privacy Policy'), findsOneWidget);

    // Agree to terms
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    // Submit valid registration
    await tester.ensureVisible(signupBtn);
    await tester.tap(signupBtn);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();

    // Navigates to Login Screen
    expect(Get.currentRoute, AppRoutes.login);
    expect(find.byType(LoginView), findsOneWidget);
  });

  testWidgets('Forgot Password Screen validates and shows confirmation with Back to Login', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: AppRoutes.forgotPassword,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();

    // Check UI
    expect(find.text('Forgot Password'), findsOneWidget);
    expect(find.text('Send Reset Link'), findsWidgets);

    // Tap send without input
    final sendBtn = find.text('Send Reset Link').last;
    await tester.tap(sendBtn);
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email or mobile number'), findsOneWidget);

    // Enter email and send
    await tester.enterText(find.widgetWithText(TextFormField, 'Email or Mobile Number'), 'user@vbranalyst.com');
    await tester.tap(sendBtn);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    // Confirmation card is displayed
    expect(find.text('Reset Link Sent!'), findsOneWidget);
    expect(find.text('Back to Login'), findsOneWidget);

    // Tap Back to Login
    await tester.tap(find.text('Back to Login'));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.login);
    expect(find.byType(LoginView), findsOneWidget);
  });

  testWidgets('Splash Screen auto-navigates directly to Select Country if logged in', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    // Simulate logged-in state with previously selected country India
    final sessionService = Get.find<SessionService>();
    sessionService.saveSession(
      user: const UserModel(id: '1', name: 'VIP', email: 'vip@vbr.com', phone: '+91 9876543210'),
      country: 'india',
    );

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: AppRoutes.splash,
        getPages: AppPages.routes,
      ),
    );

    // Advance splash timer
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    // Direct navigation to Select Country without Login flash!
    expect(Get.currentRoute, AppRoutes.selectCountry);
  });

  testWidgets('Logout clears session and navigates to Welcome Screen', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final sessionService = Get.find<SessionService>();
    sessionService.saveSession(
      user: const UserModel(id: '1', name: 'User', email: 'u@v.com', phone: '+60 123456789'),
      country: 'malaysia',
    );
    expect(sessionService.isLoggedIn.value, isTrue);

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: AppRoutes.logout,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();

    // Tap 'Yes, Logout'
    final logoutBtn = find.text('Yes, Logout');
    expect(logoutBtn, findsOneWidget);
    await tester.tap(logoutBtn);
    await tester.pumpAndSettle();

    // Session cleared and navigated to Welcome Screen
    expect(sessionService.isLoggedIn.value, isFalse);
    expect(Get.currentRoute, AppRoutes.welcome);
    expect(find.byType(WelcomeView), findsOneWidget);
  });
}
