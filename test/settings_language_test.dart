import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/bindings/initial_binding.dart';
import 'package:vbr/app/routes/app_pages.dart';
import 'package:vbr/app/theme/app_theme.dart';
import 'package:vbr/modules/settings/controllers/settings_controller.dart';
import 'package:vbr/modules/settings/views/settings_view.dart';
import 'package:vbr/screens/settings_screen.dart';

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;
    InitialBinding().dependencies();
  });

  tearDown(() {
    Get.reset();
  });

  group('Language selection shows English only', () {
    test('SettingsController defaults to English and restricts options to English only', () {
      final controller = SettingsController();

      expect(controller.currentLanguage.value, 'English');
      expect(SettingsController.defaultLanguage, 'English');
      expect(SettingsController.availableLanguages, ['English']);

      controller.setLanguage('Tamil');
      expect(controller.currentLanguage.value, 'English');

      controller.setLanguage('English');
      expect(controller.currentLanguage.value, 'English');
    });

    testWidgets('SettingsView language dialog displays English only and keeps navigation intact', (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = Get.put(SettingsController());

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const SettingsView(),
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Language'), findsOneWidget);
      expect(find.text('English >'), findsOneWidget);

      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();

      expect(find.text('Select Language'), findsOneWidget);
      expect(find.byType(SimpleDialogOption), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Bahasa Malaysia'), findsNothing);
      expect(find.text('Malay'), findsNothing);
      expect(find.text('Tamil'), findsNothing);
      expect(find.text('Hindi'), findsNothing);
      expect(find.text('Chinese'), findsNothing);

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(find.text('Select Language'), findsNothing);
      expect(controller.currentLanguage.value, 'English');
      expect(find.text('English >'), findsOneWidget);
    });

    testWidgets('SettingsScreen language dialog displays English only', (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const SettingsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('English >'), findsOneWidget);

      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();

      expect(find.text('Select Language'), findsOneWidget);
      expect(find.byType(ListTile), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Malay'), findsNothing);
      expect(find.text('Tamil'), findsNothing);
      expect(find.text('Hindi'), findsNothing);
      expect(find.text('Chinese'), findsNothing);

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(find.text('Select Language'), findsNothing);
      expect(find.text('English >'), findsOneWidget);
    });
  });
}
