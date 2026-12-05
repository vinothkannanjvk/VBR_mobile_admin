import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/bindings/initial_binding.dart';
import 'package:vbr/core/services/admin_session_service.dart';
import 'package:vbr/data/repositories/admin_repository.dart';
import 'package:vbr/data/repositories/prediction_repository.dart';
import 'package:vbr/data/repositories/results_repository.dart';
import 'package:vbr/modules/admin/auth/controllers/admin_login_controller.dart';
import 'package:vbr/modules/admin/auth/views/admin_login_view.dart';
import 'package:vbr/modules/admin/controllers/admin_controller.dart';
import 'package:vbr/modules/admin/views/admin_panel_view.dart';
import 'package:vbr/modules/admin/widgets/admin_sidebar.dart';

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;
    InitialBinding().dependencies();
  });

  tearDown(() {
    Get.reset();
  });

  AdminController registerAdminController() {
    final controller = AdminController(
      repository: Get.find<IAdminRepository>(),
      predictionRepository: Get.isRegistered<PredictionRepository>() ? Get.find<PredictionRepository>() : null,
      resultsRepository: Get.isRegistered<ResultsRepository>() ? Get.find<ResultsRepository>() : null,
    );
    Get.put<AdminController>(controller);
    return controller;
  }

  Future<void> runWithCapturedFlutterErrors(
    WidgetTester tester,
    Future<void> Function() body,
  ) async {
    final List<FlutterErrorDetails> errors = [];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      errors.add(details);
    };
    try {
      await body();
    } finally {
      FlutterError.onError = previousOnError;
    }
    expect(
      errors.map((e) => e.toString()).toList(),
      isEmpty,
      reason: 'Expected zero FlutterError / layout overflow errors',
    );
  }

  testWidgets('AdminLoginView renders without overflow on mobile and desktop', (tester) async {
    final repo = Get.find<IAdminRepository>();
    Get.put<AdminSessionService>(AdminSessionService());
    Get.put<AdminLoginController>(
      AdminLoginController(
        repository: repo,
        sessionService: Get.find<AdminSessionService>(),
      ),
    );

    for (final size in [const Size(360, 800), const Size(390, 844), const Size(1440, 900)]) {
      await runWithCapturedFlutterErrors(tester, () async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const GetMaterialApp(
            home: AdminLoginView(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Admin Portal Login'), findsOneWidget);
        expect(find.text('Sign In to Admin Panel'), findsOneWidget);
      });
    }
  });

  testWidgets('AdminPanelView renders all tabs without overflow on 360x800 mobile and 390x844 mobile', (tester) async {
    final controller = registerAdminController();
    await controller.loadAllData();

    for (final size in [const Size(360, 800), const Size(390, 844)]) {
      await runWithCapturedFlutterErrors(tester, () async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const GetMaterialApp(
            home: AdminPanelView(),
          ),
        );
        await tester.pumpAndSettle();

        // Mobile header shows hamburger button and does not show fixed sidebar outside drawer
        expect(find.byIcon(Icons.menu_rounded), findsOneWidget);

        for (final tab in AdminTab.values) {
          controller.switchTab(tab);
          await tester.pumpAndSettle();
        }

        // Verify VIP Malaysia Segment 3 banner does not clip or overflow
        controller.switchTab(AdminTab.vipNumbers);
        controller.setVipCountry('Malaysia');
        controller.setVipMalaysiaSegment('east_malaysia');
        await tester.pumpAndSettle();
        expect(find.textContaining('Sabah 88'), findsWidgets);

        // Verify VIP India 2x2 grid on narrow mobile
        controller.setVipCountry('India');
        await tester.pumpAndSettle();
        expect(find.text('Dear and Kerala'), findsWidgets);

        // Verify Predictions India & Malaysia Segment 3
        controller.switchTab(AdminTab.predictions);
        controller.setPredictionCountry('Malaysia');
        controller.setPredictionMalaysiaSegment('east_malaysia');
        await tester.pumpAndSettle();
        controller.setPredictionCountry('India');
        await tester.pumpAndSettle();

        // Verify Follow & Results Proof with Malaysia segments on narrow mobile
        controller.switchTab(AdminTab.weeklyMonthlyFollow);
        controller.setFollowCountry('Malaysia');
        await tester.pumpAndSettle();

        controller.switchTab(AdminTab.resultsProof);
        controller.setResultCountry('Malaysia');
        await tester.pumpAndSettle();
      });
    }
  });

  testWidgets('Mobile Drawer opens via menu button, switches tab, and closes automatically', (tester) async {
    final controller = registerAdminController();
    await controller.loadAllData();

    await runWithCapturedFlutterErrors(tester, () async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const GetMaterialApp(
          home: AdminPanelView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(controller.currentTab.value, AdminTab.dashboard);
      expect(find.byType(Drawer), findsNothing);

      // Tap hamburger menu icon in mobile AdminHeader
      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(Drawer), findsOneWidget);
      expect(find.byType(AdminSidebar), findsOneWidget);

      // Tap VIP Numbers inside the Drawer
      await tester.tap(find.text('VIP Numbers').last);
      await tester.pumpAndSettle();

      // Tab switched AND Drawer automatically closed
      expect(controller.currentTab.value, AdminTab.vipNumbers);
      expect(find.byType(Drawer), findsNothing);
    });
  });

  testWidgets('Desktop 1440x900 preserves fixed sidebar and desktop layout without overflow', (tester) async {
    final controller = registerAdminController();
    await controller.loadAllData();

    await runWithCapturedFlutterErrors(tester, () async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const GetMaterialApp(
          home: AdminPanelView(),
        ),
      );
      await tester.pumpAndSettle();

      // Desktop layout renders permanent AdminSidebar and no mobile drawer hamburger
      expect(find.byType(AdminSidebar), findsOneWidget);
      expect(find.byIcon(Icons.menu_rounded), findsNothing);

      for (final tab in [
        AdminTab.dashboard,
        AdminTab.vipNumbers,
        AdminTab.predictions,
        AdminTab.weeklyMonthlyFollow,
        AdminTab.resultsProof,
        AdminTab.notifications,
        AdminTab.appContent,
        AdminTab.settings,
      ]) {
        controller.switchTab(tab);
        await tester.pumpAndSettle();
      }
    });
  });
}
