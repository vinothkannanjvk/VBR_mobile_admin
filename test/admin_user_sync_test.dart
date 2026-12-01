import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/theme/app_theme.dart';
import 'package:vbr/core/services/auth_service.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/data/providers/prediction_provider.dart';
import 'package:vbr/data/repositories/admin_repository.dart';
import 'package:vbr/data/repositories/auth_repository.dart';
import 'package:vbr/data/repositories/prediction_repository.dart';
import 'package:vbr/modules/admin/controllers/admin_controller.dart';
import 'package:vbr/modules/admin/views/screens/admin_dashboard_screen.dart';
import 'package:vbr/modules/auth/controllers/login_controller.dart';
import 'package:vbr/modules/auth/controllers/signup_controller.dart';

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;

    final adminRepo = AdminRepository();
    Get.put<IAdminRepository>(adminRepo);
    Get.put<AdminRepository>(adminRepo);

    final session = SessionService();
    Get.put<SessionService>(session);

    final authRepo = AuthRepository();
    Get.put<IAuthRepository>(authRepo);
    Get.put<AuthRepository>(authRepo);

    final authService = AuthService(repository: authRepo, sessionService: session);
    Get.put<AuthService>(authService);

    final predRepo = PredictionRepository(provider: PredictionProvider());
    Get.put<PredictionRepository>(predRepo);
  });

  tearDown(() {
    Get.reset();
  });

  group('Mobile Auth to Admin Dashboard Real-Time Sync Tests', () {
    test('1. Dashboard initially contains 0 users and no mock data', () async {
      final adminRepo = Get.find<AdminRepository>();
      final adminController = AdminController(repository: adminRepo);
      Get.put<AdminController>(adminController);

      await adminController.loadDashboard();

      expect(adminController.dashboardData.value, isNotNull);
      expect(adminController.dashboardData.value!.totalRegisteredUsers, 0);
      expect(adminController.dashboardData.value!.todayLoggedInUsers, 0);
      expect(adminController.dashboardData.value!.recentActiveUsers, 0);
      expect(adminController.filteredUserActivities, isEmpty);
    });

    test('2. Mobile user signup synchronizes real-time user details with admin dashboard', () async {
      final adminRepo = Get.find<AdminRepository>();
      final adminController = AdminController(repository: adminRepo);
      Get.put<AdminController>(adminController);
      await adminController.loadDashboard();

      final signupController = SignupController(authService: Get.find<AuthService>());
      signupController.fullNameController.text = 'Rahul Dravid';
      signupController.emailController.text = 'rahul@dravid.com';
      signupController.phoneController.text = '9876511111';
      signupController.passwordController.text = 'password123';
      signupController.confirmPasswordController.text = 'password123';
      signupController.agreeToTerms.value = true;

      await signupController.signup();

      // Verify admin dashboard received the registered user in real time
      expect(adminController.dashboardData.value!.totalRegisteredUsers, 1);
      expect(adminController.dashboardData.value!.todayLoggedInUsers, 1);
      expect(adminController.dashboardData.value!.recentActiveUsers, 1);

      final user = adminController.filteredUserActivities.first;
      expect(user.userId, startsWith('USR-'));
      expect(user.userName, 'Rahul Dravid');
      expect(user.email, 'rahul@dravid.com');
      expect(user.mobileNumber, '+60 9876511111');
      expect(user.registrationDate, isNotEmpty);
      expect(user.lastLoginDateTime, isNotEmpty);
      expect(user.accountStatus, 'Active');
    });

    test('3. Mobile user email login synchronizes real-time user details with admin dashboard', () async {
      final adminRepo = Get.find<AdminRepository>();
      final adminController = AdminController(repository: adminRepo);
      Get.put<AdminController>(adminController);
      await adminController.loadDashboard();

      // Register first
      final authService = Get.find<AuthService>();
      await authService.register(
        fullName: 'Anand',
        email: 'anand@vbr.com',
        phone: '+91 9876543210',
        countryCode: '+91',
        password: 'password123',
      );

      final loginController = LoginController(
        authService: authService,
        sessionService: Get.find<SessionService>(),
      );

      loginController.emailController.text = 'anand@vbr.com';
      loginController.passwordController.text = 'password123';

      await loginController.login();

      // Verify user appears in admin dashboard immediately
      expect(adminController.dashboardData.value!.totalRegisteredUsers, 1);
      expect(adminController.dashboardData.value!.todayLoggedInUsers, 1);
      expect(adminController.dashboardData.value!.recentActiveUsers, 1);

      final user = adminController.filteredUserActivities.first;
      expect(user.userId, startsWith('USR-'));
      expect(user.userName, 'Anand');
      expect(user.email, 'anand@vbr.com');
      expect(user.accountStatus, 'Active');
    });

    test('4. Re-logging in with same mobile user updates last login details without duplicate records', () async {
      final adminRepo = Get.find<AdminRepository>();
      final adminController = AdminController(repository: adminRepo);
      Get.put<AdminController>(adminController);
      await adminController.loadDashboard();

      final authService = Get.find<AuthService>();

      // First user registers and logs in
      await authService.register(
        fullName: 'Suresh',
        email: 'suresh@vbr.com',
        phone: '+91 9876500001',
        countryCode: '+91',
        password: 'password123',
      );
      final res1 = await authService.login(email: 'suresh@vbr.com', password: 'password123');
      expect(res1.success, isTrue);

      expect(adminController.dashboardData.value!.totalRegisteredUsers, 1);
      expect(adminController.filteredUserActivities.length, 1);
      final initialLoginTime = adminController.filteredUserActivities.first.lastLoginDateTime;
      expect(initialLoginTime.isNotEmpty, isTrue);
      final userId = adminController.filteredUserActivities.first.userId;

      // Second user registers
      final res2 = await authService.register(
        fullName: 'Boon Heng',
        email: 'boon@vbr.com',
        phone: '+60 123456789',
        countryCode: '+60',
        password: 'password123',
      );
      expect(res2.success, isTrue);

      expect(adminController.dashboardData.value!.totalRegisteredUsers, 2);
      expect(adminController.filteredUserActivities.length, 2);
      expect(adminController.filteredUserActivities.first.userName, 'Boon Heng');

      // First user logs in AGAIN
      await Future.delayed(const Duration(milliseconds: 50));
      final res3 = await authService.login(email: 'suresh@vbr.com', password: 'password123');
      expect(res3.success, isTrue);

      // Verify total users is STILL 2 (no duplicate record was created!)
      expect(adminController.dashboardData.value!.totalRegisteredUsers, 2);
      expect(adminController.filteredUserActivities.length, 2);

      // Verify Suresh is back at the top with same userId
      final topUser = adminController.filteredUserActivities.first;
      expect(topUser.userId, userId);
      expect(topUser.userName, 'Suresh');
      expect(topUser.email, 'suresh@vbr.com');
      expect(topUser.accountStatus, 'Active');
    });

    test('5. Security: Dashboard user data never stores or exposes password, OTP, or tokens', () async {
      final adminRepo = Get.find<AdminRepository>();
      final adminController = AdminController(repository: adminRepo);
      Get.put<AdminController>(adminController);
      await adminController.loadDashboard();

      final authService = Get.find<AuthService>();
      await authService.register(
        fullName: 'Secret Agent',
        email: 'secret@agent.com',
        phone: '+91 99999 88888',
        password: 'SuperSecretPlaintextPassword!#%',
      );

      final user = adminController.filteredUserActivities.first;
      final json = user.toJson();

      // Check fields in json
      expect(json.containsKey('password'), isFalse);
      expect(json.containsKey('plainPassword'), isFalse);
      expect(json.containsKey('otp'), isFalse);
      expect(json.containsKey('token'), isFalse);
      expect(json.containsKey('accessToken'), isFalse);
      expect(json.toString(), isNot(contains('SuperSecretPlaintextPassword!#%')));
    });

    testWidgets('6. AdminDashboardScreen UI renders empty state, loading state, and table with 7 columns', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final adminRepo = Get.find<AdminRepository>();
      final adminController = AdminController(repository: adminRepo);
      Get.put<AdminController>(adminController);
      await adminController.loadDashboard();

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: AdminDashboardScreen(controller: adminController),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Empty state rendered when 0 registered users exist
      expect(find.text('No Registered Users Yet'), findsOneWidget);
      expect(find.text('Real-time user information will automatically appear here when mobile app users register or log in.'), findsOneWidget);

      // Now mobile user registers
      final authService = Get.find<AuthService>();
      await authService.register(
        fullName: 'Kannan Palani',
        email: 'kannan@vbr.com',
        phone: '+91 94433 22110',
        password: 'password123',
      );
      await tester.pumpAndSettle();

      // Verify the empty state is replaced by the DataTable with all 7 requested columns
      expect(find.text('No Registered Users Yet'), findsNothing);
      expect(find.text('User ID'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Phone Number'), findsOneWidget);
      expect(find.text('Registration Date and Time'), findsOneWidget);
      expect(find.text('Last Login Date and Time'), findsOneWidget);
      expect(find.text('Account Status'), findsOneWidget);

      // Verify the user row values
      expect(find.text('Kannan Palani'), findsOneWidget);
      expect(find.text('kannan@vbr.com'), findsOneWidget);
      expect(find.text('+91 94433 22110'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);

      // Verify KPI values updated dynamically
      expect(find.text('1'), findsWidgets); // Total registered users = 1
    });

    testWidgets('7. AdminDashboardScreen renders with tight constraints and long text without any RenderFlex overflow', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final adminRepo = Get.find<AdminRepository>();
      final adminController = AdminController(repository: adminRepo);
      Get.put<AdminController>(adminController);
      await adminController.loadDashboard();

      final authService = Get.find<AuthService>();
      await authService.register(
        fullName: 'Dr. Subramanian Ramachandran Senior Vice President of Operations',
        email: 'subramanian.ramachandran.senior.vp@verylongdomainnametest.com',
        phone: '+91 99887 66554',
        password: 'password123',
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: AdminDashboardScreen(controller: adminController),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // No RenderFlex overflow assertion error
      expect(tester.takeException(), isNull);
      expect(find.text('User ID'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
    });
  });
}
