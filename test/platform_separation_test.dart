import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/routes/admin_routes.dart';
import 'package:vbr/core/services/admin_session_service.dart';
import 'package:vbr/main.dart';
import 'package:vbr/modules/admin/auth/controllers/admin_login_controller.dart';
import 'package:vbr/modules/admin/auth/views/admin_login_view.dart';
import 'package:vbr/modules/admin/views/admin_panel_view.dart';
import 'package:vbr/modules/splash/views/splash_view.dart';

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('Platform Separation: Native Mobile (isWeb: false) loads ONLY Mobile App', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    // When running on mobile emulator/simulator/device (isWebOverride: false)
    await tester.pumpWidget(const VbrApp(isWebOverride: false));
    await tester.pump(const Duration(milliseconds: 300));

    // Mobile App widget is mounted
    expect(find.byType(VbrMobileApp), findsOneWidget);
    expect(find.byType(VbrAdminApp), findsNothing);

    // Initial view is Mobile SplashView
    expect(find.byType(SplashView), findsOneWidget);
    expect(find.byType(AdminLoginView), findsNothing);
    expect(find.byType(AdminPanelView), findsNothing);
  });

  testWidgets('Platform Separation: Web Browser (isWeb: true) loads ONLY Admin Panel App', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    // When running on Chrome/Safari/Web (isWebOverride: true)
    await tester.pumpWidget(const VbrApp(isWebOverride: true));
    await tester.pumpAndSettle();

    // Admin App widget is mounted
    expect(find.byType(VbrAdminApp), findsOneWidget);
    expect(find.byType(VbrMobileApp), findsNothing);

    // Initial view is AdminLoginView
    expect(find.byType(AdminLoginView), findsOneWidget);
    expect(find.text('Admin Portal Login'), findsOneWidget);
    expect(find.text('Sign In to Admin Panel'), findsOneWidget);
    expect(find.byType(SplashView), findsNothing);
  });

  testWidgets('Admin Login and Session flow works cleanly on Web', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const VbrApp(isWebOverride: true));
    await tester.pumpAndSettle();

    expect(find.byType(AdminLoginView), findsOneWidget);

    // Submit prefilled admin credentials (admin@vbr.com / Admin@123456789)
    final adminLoginController = Get.find<AdminLoginController>();
    expect(adminLoginController.emailController.text, 'admin@vbr.com');
    expect(adminLoginController.passwordController.text, 'Admin@123456789');

    final signInBtn = find.text('Sign In to Admin Panel');
    expect(signInBtn, findsOneWidget);

    await tester.tap(signInBtn);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    // Navigates to Admin Panel View
    expect(find.byType(AdminPanelView), findsOneWidget);
    expect(Get.currentRoute, AdminRoutes.panel);

    // Admin session is active
    final adminSession = Get.find<AdminSessionService>();
    expect(adminSession.isAdminLoggedIn.value, isTrue);
    expect(adminSession.adminEmail.value, 'admin@vbr.com');
  });
}
