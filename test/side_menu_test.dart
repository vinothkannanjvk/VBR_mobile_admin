import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/bindings/initial_binding.dart';
import 'package:vbr/app/routes/app_pages.dart';
import 'package:vbr/app/routes/app_routes.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/data/models/auth_model.dart';
import 'package:vbr/modules/country_home/views/country_home_view.dart';
import 'package:vbr/modules/side_menu/views/side_menu_view.dart';
import 'package:vbr/modules/welcome/views/welcome_view.dart';

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;
    InitialBinding().dependencies();
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('Side menu contains Country Selection above Settings and navigates correctly', (WidgetTester tester) async {
    Get.find<SessionService>().isLoggedIn.value = true;
    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: AppRoutes.sideMenu,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();

    // Verify all options exist
    expect(find.text('Country Selection'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('About Us'), findsOneWidget);
    expect(find.text('Terms and Conditions'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);

    // Verify removed items do NOT exist
    expect(find.text('Home'), findsNothing);
    expect(find.text('Results History'), findsNothing);
    expect(find.text('VIP Number Watch'), findsNothing);
    expect(find.text('Monthly Follow Number'), findsNothing);
    expect(find.text('Share App'), findsNothing);
    expect(find.text('Rate App'), findsNothing);

    // Verify order: Country Selection directly above Settings
    final countrySelectionY = tester.getTopLeft(find.text('Country Selection')).dy;
    final settingsY = tester.getTopLeft(find.text('Settings')).dy;
    final notificationsY = tester.getTopLeft(find.text('Notifications')).dy;
    final aboutUsY = tester.getTopLeft(find.text('About Us')).dy;
    final termsY = tester.getTopLeft(find.text('Terms and Conditions')).dy;
    final privacyY = tester.getTopLeft(find.text('Privacy Policy')).dy;
    final logoutY = tester.getTopLeft(find.text('Logout')).dy;

    expect(countrySelectionY < settingsY, isTrue);
    expect(settingsY < notificationsY, isTrue);
    expect(notificationsY < aboutUsY, isTrue);
    expect(aboutUsY < termsY, isTrue);
    expect(termsY < privacyY, isTrue);
    expect(privacyY < logoutY, isTrue);

    // Click Country Selection and verify navigation to Select Country
    await tester.tap(find.text('Country Selection'));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.selectCountry);
    expect(find.text('Select Country'), findsOneWidget);
    expect(find.text('Malaysia'), findsOneWidget);
    expect(find.text('Singapore'), findsOneWidget);
    expect(find.text('India'), findsOneWidget);
  });

  testWidgets('Hamburger menu button opens the side menu drawer from the left', (WidgetTester tester) async {
    Get.find<SessionService>().isLoggedIn.value = true;
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: AppRoutes.countryHome,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();

    // Verify Country Home is visible
    expect(find.byType(CountryHomeView), findsOneWidget);

    // Verify no bottom sheet exists
    expect(find.byType(BottomSheet), findsNothing);

    // Find the hamburger menu button in the AppBar
    final menuButtonFinder = find.byIcon(Icons.menu_rounded);
    expect(menuButtonFinder, findsOneWidget);

    // Tap hamburger menu icon
    await tester.tap(menuButtonFinder);
    await tester.pumpAndSettle();

    // Verify SideMenuView drawer is opened
    expect(find.byType(Drawer), findsOneWidget);
    expect(find.byType(SideMenuView), findsOneWidget);

    // Verify drawer is positioned on the left side of screen
    final drawerTopLeft = tester.getTopLeft(find.byType(Drawer));
    expect(drawerTopLeft.dx, 0.0);

    // Verify all options are visible inside the open drawer
    expect(find.text('Country Selection'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('About Us'), findsOneWidget);
    expect(find.text('Terms and Conditions'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);

    // Tap 'Privacy Policy' in drawer and verify GetX navigation
    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();

    expect(Get.currentRoute, AppRoutes.privacy);
    expect(find.text('Privacy Policy'), findsWidgets);
  });

  testWidgets('Side menu icon is hidden on pre-login screens, visible after login, and hidden automatically on logout', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final session = Get.find<SessionService>();
    expect(session.isLoggedIn.value, isFalse);

    // 1. Pre-login screens: Welcome, Login, Signup, Forgot Password, Terms, Privacy
    for (final route in [
      AppRoutes.welcome,
      AppRoutes.login,
      AppRoutes.signup,
      AppRoutes.forgotPassword,
      AppRoutes.terms,
      AppRoutes.privacy,
    ]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pumpWidget(
        GetMaterialApp(
          key: ValueKey('pre-$route'),
          initialRoute: route,
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byIcon(Icons.menu_rounded),
        findsNothing,
        reason: 'Side menu icon must be hidden on pre-login route $route',
      );
    }

    // 2. User logs in -> side menu icon appears on post-login screen
    await session.saveSession(
      user: const UserModel(id: 'u1', name: 'Test User', email: 'u@vbr.com', phone: '123456'),
      country: 'malaysia',
      token: 'jwt-token',
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(
      GetMaterialApp(
        key: const ValueKey('post-login-home'),
        initialRoute: AppRoutes.countryHome,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);

    // 3. Logout clears session -> side menu icon hides automatically & WelcomeView has no menu icon
    await session.clearSession();
    await tester.pump();
    expect(find.byIcon(Icons.menu_rounded), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(
      GetMaterialApp(
        key: const ValueKey('post-logout-welcome'),
        initialRoute: AppRoutes.welcome,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeView), findsOneWidget);
    expect(find.byIcon(Icons.menu_rounded), findsNothing);
  });
}
