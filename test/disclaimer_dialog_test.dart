import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/bindings/initial_binding.dart';
import 'package:vbr/app/routes/app_pages.dart';
import 'package:vbr/app/routes/app_routes.dart';
import 'package:vbr/app/theme/app_theme.dart';
import 'package:vbr/modules/welcome/controllers/welcome_controller.dart';
import 'package:vbr/modules/welcome/views/welcome_view.dart';
import 'package:vbr/modules/welcome/widgets/disclaimer_dialog.dart';

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;
    InitialBinding().dependencies();
  });

  tearDown(() {
    Get.reset();
  });

  group('DisclaimerDialog Widget Unit Tests', () {
    testWidgets('Renders Disclaimer popup with Title, Content, 18+ red warning, and action buttons', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      bool agreed = false;
      bool cancelled = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: DisclaimerDialog(
              onAgree: () {
                agreed = true;
              },
              onCancel: () {
                cancelled = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Popup Title: DISCLAIMER
      expect(find.text('DISCLAIMER'), findsOneWidget);

      // Verify top 18+ badge is removed and only exists inside content
      expect(find.text('18+'), findsNothing);
      expect(find.textContaining('(18+)'), findsOneWidget);

      // Popup Content contains exact wording in simple clean text
      expect(
        find.text(
          'For informational & entertainment purposes only.\nThis app does not offer real-money gambling or betting,\nand does not guarantee winning results. (18+)',
        ),
        findsOneWidget,
      );

      // Buttons
      expect(find.text('I Agree & Continue'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      // Test Cancel
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(cancelled, isTrue);
      expect(agreed, isFalse);

      // Test Agree
      await tester.tap(find.text('I Agree & Continue'));
      await tester.pumpAndSettle();
      expect(agreed, isTrue);
    });
  });

  group('WelcomeController & WelcomeView Disclaimer Flow Tests', () {
    testWidgets('Clicking "LET\'S GO! >>" immediately displays disclaimer popup before navigating', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      Get.put(WelcomeController());

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const WelcomeView(),
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Ensure dialog is not initially visible
      expect(find.text('DISCLAIMER'), findsNothing);

      // Tap "LET'S GO! >>"
      final letsGoButton = find.text("LET'S GO! >>");
      expect(letsGoButton, findsOneWidget);
      await tester.tap(letsGoButton);
      await tester.pumpAndSettle();

      // Immediately display disclaimer popup
      expect(find.text('DISCLAIMER'), findsOneWidget);
      expect(find.text('I Agree & Continue'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      // PopScope prevents system back dismiss
      final popScope = tester.widget<PopScope>(find.byType(PopScope));
      expect(popScope.canPop, isFalse);
    });

    testWidgets('Clicking "Cancel" closes the popup and remains on Welcome screen', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      Get.put(WelcomeController());

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          initialRoute: AppRoutes.welcome,
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Tap LET'S GO!
      await tester.tap(find.text("LET'S GO! >>"));
      await tester.pumpAndSettle();

      expect(find.text('DISCLAIMER'), findsOneWidget);

      // Click Cancel
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Dialog closed, user remains on Welcome screen
      expect(find.text('DISCLAIMER'), findsNothing);
      expect(Get.currentRoute, AppRoutes.welcome);
      expect(find.text("LET'S GO! >>"), findsOneWidget);
    });

    testWidgets('Clicking "I Agree & Continue" closes the popup and navigates to Login screen', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      Get.put(WelcomeController());

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          initialRoute: AppRoutes.welcome,
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Tap LET'S GO!
      await tester.tap(find.text("LET'S GO! >>"));
      await tester.pumpAndSettle();

      expect(find.text('DISCLAIMER'), findsOneWidget);

      // Click "I Agree & Continue"
      await tester.tap(find.text('I Agree & Continue'));
      await tester.pumpAndSettle();

      // Dialog closed, navigated to Login screen
      expect(find.text('DISCLAIMER'), findsNothing);
      expect(Get.currentRoute, AppRoutes.login);
    });
  });
}
