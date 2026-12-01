import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/bindings/initial_binding.dart';
import 'package:vbr/app/routes/app_pages.dart';
import 'package:vbr/app/routes/app_routes.dart';
import 'package:vbr/app/theme/app_theme.dart';

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;
    InitialBinding().dependencies();
  });

  tearDown(() {
    Get.reset();
  });

  final routesToTest = <String, String>{
    'Splash': AppRoutes.splash,
    'Welcome': AppRoutes.welcome,
    'Login': AppRoutes.login,
    'SignUp': AppRoutes.signup,
    'ForgotPassword': AppRoutes.forgotPassword,
    'SelectCountry': AppRoutes.selectCountry,
    'CountryHome': AppRoutes.countryHome,
    'MPT': AppRoutes.mpt,
    'Pool': AppRoutes.pool,
    'IndiaHome': AppRoutes.indiaHome,
    'KeralaGuessing': AppRoutes.keralaGuessing,
    'ResultsLatest': AppRoutes.resultsLatest,
    'ResultsAll': AppRoutes.resultsAll,
    'VIPWatch': AppRoutes.vipWatch,
    'MonthlyFollow': AppRoutes.monthlyFollow,
    'SideMenu': AppRoutes.sideMenu,
    'Settings': AppRoutes.settings,
    'Notifications': AppRoutes.notifications,
    'AboutUs': AppRoutes.aboutUs,
    'Terms': AppRoutes.terms,
    'Privacy': AppRoutes.privacy,
    'Logout': AppRoutes.logout,
    'ResultProof': AppRoutes.resultProof,
  };

  for (final entry in routesToTest.entries) {
    testWidgets('MVVM Screen renders without error: ${entry.key}', (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      // Find the page definition and trigger its binding
      final page = AppPages.routes.firstWhere((p) => p.name == entry.value);
      page.binding?.dependencies();

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: page.page(),
          getPages: AppPages.routes,
        ),
      );
      if (entry.key == 'Splash') {
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
      } else {
        await tester.pump(const Duration(milliseconds: 100));
      }

      final err = tester.takeException();
      if (err != null) {
        debugPrint('ERROR in ${entry.key}: $err');
      }
      expect(err, isNull, reason: 'Failed rendering ${entry.key}');
    });
  }
}
