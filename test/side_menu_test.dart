import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/bindings/initial_binding.dart';
import 'package:vbr/app/routes/app_pages.dart';
import 'package:vbr/app/routes/app_routes.dart';
import 'package:vbr/modules/country_home/views/country_home_view.dart';
import 'package:vbr/modules/side_menu/views/side_menu_view.dart';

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
}
