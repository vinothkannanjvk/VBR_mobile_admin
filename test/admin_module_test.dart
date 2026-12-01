import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/bindings/initial_binding.dart';
import 'package:vbr/app/routes/admin_pages.dart';
import 'package:vbr/app/routes/admin_routes.dart';
import 'package:vbr/core/widgets/country_flag.dart';
import 'package:vbr/data/models/admin_model.dart';
import 'package:vbr/data/repositories/admin_repository.dart';
import 'package:vbr/data/repositories/prediction_repository.dart';
import 'package:vbr/data/repositories/results_repository.dart';
import 'package:vbr/modules/admin/controllers/admin_controller.dart';
import 'package:vbr/modules/admin/views/screens/admin_content_screen.dart';
import 'package:vbr/modules/admin/views/screens/admin_dashboard_screen.dart';
import 'package:vbr/modules/admin/views/screens/admin_notifications_screen.dart';
import 'package:vbr/modules/admin/views/screens/admin_predictions_screen.dart';
import 'package:vbr/modules/admin/views/screens/admin_results_proof_screen.dart';
import 'package:vbr/modules/admin/views/screens/admin_settings_screen.dart';
import 'package:vbr/modules/admin/views/screens/admin_vip_screen.dart';
import 'package:vbr/modules/admin/views/screens/admin_weekly_monthly_follow_screen.dart';
import 'package:vbr/modules/vip_watch/controllers/vip_watch_controller.dart';

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;
    InitialBinding().dependencies();
  });

  tearDown(() {
    Get.reset();
  });

  group('Admin API & Repository Tests', () {
    test('AdminRepository returns initial dashboard and management data without mock data', () async {
      final repo = Get.find<IAdminRepository>();

      // Dashboard
      final dashboard = await repo.getDashboardData();
      expect(dashboard.totalRegisteredUsers, 0);
      expect(dashboard.todayLoggedInUsers, 0);
      expect(dashboard.newRegistrationsToday, 0);
      expect(dashboard.recentActiveUsers, 0);
      expect(dashboard.userActivities, isEmpty);
      expect(dashboard.totalCountries, 3);
      expect(dashboard.mobileAppConnected, isTrue);

      // VIP Numbers
      final vipList = await repo.getVipNumbers();
      expect(vipList.length, 3);
      expect(vipList.first.country, 'Malaysia');
      expect(vipList.first.numbers, contains('9087'));

      // Results & Proof
      final results = await repo.getResults();
      expect(results.length, 3);
      expect(results.first.firstPrize, '9087');

      // Notifications
      final notifs = await repo.getNotifications();
      expect(notifs.length, 3);
      expect(notifs.first.title, "Today's 4D Prediction");

      // App Content
      final content = await repo.getContent('about_us');
      expect(content.title, 'About Us');
      expect(content.content, contains('VBR is a prediction and results information platform'));

      // Settings
      final settings = await repo.getSettings();
      expect(settings.adminName, 'Admin');
      expect(settings.adminEmail, 'admin@vbr.com');
      expect(settings.roles.length, 4);
    });

    test('AdminRepository CRUD operations work properly', () async {
      final repo = Get.find<IAdminRepository>();

      // Send new notification
      final newNotif = await repo.sendNotification(
        title: 'Flash Test Alert',
        message: 'This is a test notification',
        audience: 'Malaysia',
      );
      expect(newNotif.title, 'Flash Test Alert');
      final notifs = await repo.getNotifications();
      expect(notifs.first.title, 'Flash Test Alert');

      // Save content
      final updatedContent = await repo.saveContent(
        const AdminAppContentItem(
          id: 'welcome',
          contentType: 'welcome',
          title: 'Welcome Updated',
          content: 'New content body',
          updatedAt: '24 Nov 2026',
        ),
      );
      expect(updatedContent.title, 'Welcome Updated');

      // Toggle role
      await repo.toggleRole('4', true);
      final settings = await repo.getSettings();
      expect(settings.roles.firstWhere((r) => r.id == '4').isActive, isTrue);

      // Predictions CRUD
      final predictions = await repo.getPredictions();
      expect(predictions.length, 5);
      final mptPred = await repo.getPredictionBySegment('mpt');
      expect(mptPred, isNotNull);
      expect(mptPred!.todayFocus, '9087');
      expect(mptPred.baseNumbers.length, 7);

      final dailyPred = await repo.getPredictionBySegment('daily_draw');
      expect(dailyPred, isNotNull);
      expect(dailyPred!.todayFocus, '5678');

      final eastPred = await repo.getPredictionBySegment('east_malaysia');
      expect(eastPred, isNotNull);
      expect(eastPred!.todayFocus, '4321');

      // Update prediction
      final updatedMpt = mptPred.copyWith(todayFocus: '1122');
      await repo.savePrediction(updatedMpt);
      final refetched = await repo.getPredictionBySegment('mpt');
      expect(refetched!.todayFocus, '1122');
    });
  });

  group('Admin Panel Widget & Screen Tests', () {
    testWidgets('AdminPanelView renders shell, sidebar, and dashboard screen', (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: AdminRoutes.panel,
          getPages: AdminPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Check VBR ADMIN logo & badge
      expect(find.text('VBR'), findsWidgets);
      expect(find.text('ADMIN'), findsWidgets);

      // Check Header & Connection status
      expect(find.text('VBR Admin Panel'), findsWidgets);
      expect(find.text('Mobile App: Connected'), findsOneWidget);

      // Check all 7 sidebar menu items
      expect(find.text('Dashboard'), findsWidgets);
      expect(find.text('Prediction Numbers'), findsOneWidget);
      expect(find.text('VIP Numbers'), findsOneWidget);
      expect(find.text('Results & Proof'), findsOneWidget);
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('App Content'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);

      // Dashboard screen content rendered
      expect(find.byType(AdminDashboardScreen), findsOneWidget);
      expect(find.text('Total Registered Users'), findsOneWidget);
      expect(find.text("Today's Logged-in Users"), findsOneWidget);
      expect(find.text('New Registrations Today'), findsOneWidget);
      expect(find.text('Recent User Login Activity'), findsWidgets);
      // Clean empty state shown when no users exist
      expect(find.text('No Registered Users Yet'), findsOneWidget);

      // Now record a real-time mobile user login
      final adminController = Get.find<AdminController>();
      adminController.recordUserLogin(
        AdminUserActivityItem(
          userId: 'USR-1001',
          userName: 'Vinoth Kannan',
          email: 'vinoth@vbr.com',
          mobileNumber: '+91 98765 42120',
          registrationDate: '30 Nov 2026, 10:15 AM',
          lastLoginDateTime: '30 Nov 2026, 10:15 AM',
          lastLoginTimestamp: DateTime.now(),
          accountStatus: 'Active',
        ),
      );
      await tester.pumpAndSettle();

      // DataTable headers and user row now displayed dynamically
      expect(find.text('User ID'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Phone Number'), findsOneWidget);
      expect(find.text('Registration Date and Time'), findsOneWidget);
      expect(find.text('Last Login Date and Time'), findsOneWidget);
      expect(find.text('Account Status'), findsOneWidget);
      expect(find.text('USR-1001'), findsOneWidget);
      expect(find.text('Vinoth Kannan'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
    });

    testWidgets('Switching tabs to VIP Numbers renders AdminVipScreen with Today Focus field and table', (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: AdminRoutes.panel,
          getPages: AdminPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Tap on VIP Numbers in sidebar
      await tester.tap(find.text('VIP Numbers'));
      await tester.pumpAndSettle();

      expect(find.byType(AdminVipScreen), findsOneWidget);
      expect(find.text('Add / Edit VIP Numbers'), findsOneWidget);
      expect(find.text('Recent VIP Updates'), findsOneWidget);
      expect(find.text('Today Focus Number'), findsWidgets);
      expect(find.text('Magnum / Sports Toto / MPT'), findsWidgets);
      expect(find.text('9087'), findsWidgets);

      // Verify all 3 Malaysia segments are present
      expect(find.text('Segment 1 • MPT / Magnum / Toto'), findsOneWidget);
      expect(find.text('Segment 2 • Grand Dragon / 9 Lotto'), findsOneWidget);
      expect(find.text('Segment 3 • Sabah 88 / Sarawak / Sandakan'), findsOneWidget);

      // Verify 3D and 4D number buttons are NOT present in VIP Numbers screen
      expect(find.text('+ Add Numbers'), findsNothing);

      // Verify Today Focus is editable via TextFormField
      final focusInput = find.byType(TextFormField).first;
      expect(focusInput, findsOneWidget);
      await tester.enterText(focusInput, '7788');
      await tester.pumpAndSettle();
      expect(find.text('7788'), findsOneWidget);

      // Tap Segment 2 (Grand Dragon / 9 Lotto)
      await tester.tap(find.text('Segment 2 • Grand Dragon / 9 Lotto'));
      await tester.pumpAndSettle();

      expect(find.text('5678'), findsWidgets);
      expect(find.text('GD / 9L'), findsWidgets);

      // Tap India country chip
      await tester.tap(find.text('India').first);
      await tester.pumpAndSettle();

      // Verify India VIP layout with 4 categories exactly matching mobile app
      expect(find.text('Dear and Kerala'), findsWidgets);
      expect(find.text('VIP'), findsWidgets);
      expect(find.text('All show match'), findsOneWidget);
      expect(find.text('Special Formula Predictions (India)'), findsOneWidget);
      expect(find.text('All Board'), findsOneWidget);
      expect(find.text('ABC'), findsWidgets);
      expect(find.text('AB / AC / BC'), findsOneWidget);
      expect(find.text('4D'), findsWidgets);

      // Verify 4 editable text fields for India VIP categories
      expect(find.byType(TextFormField), findsNWidgets(4));
    });

    testWidgets('Sidebar contains Weekly and Monthly Follow Number below VIP Numbers and navigates to separate screen with image upload', (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 1100));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: AdminRoutes.panel,
          getPages: AdminPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Verify menu item is present in sidebar
      expect(find.text('Weekly and Monthly Follow Number'), findsOneWidget);

      // Tap on Weekly and Monthly Follow Number in sidebar
      await tester.tap(find.text('Weekly and Monthly Follow Number'));
      await tester.pumpAndSettle();

      // Screen rendered
      expect(find.byType(AdminWeeklyMonthlyFollowScreen), findsOneWidget);
      expect(find.text('Weekly and Monthly Follow Number Image Management'), findsOneWidget);

      // Verify image preview and actions
      expect(find.text('🔄 Replace Image'), findsWidgets);
      expect(find.text('🗑️ Delete Image'), findsWidgets);
      expect(find.text('💾 Save Image'), findsWidgets);

      // Filter by Segment 2 (Grand Dragon / 9 Lotto)
      await tester.tap(find.text('Segment 2 • Grand Dragon / 9 Lotto').first);
      await tester.pumpAndSettle();

      expect(find.text('Segment 2'), findsOneWidget);
      expect(find.text('Daily Draw Grand Dragon / 9 Lotto'), findsWidgets);

      // Test Replace Image
      await tester.tap(find.text('🔄 Replace Image').first);
      await tester.pumpAndSettle();

      // Test Save Image
      await tester.tap(find.text('💾 Save Image').first);
      await tester.pumpAndSettle();

      // Test Delete Image
      await tester.tap(find.text('🗑️ Delete Image').first);
      await tester.pumpAndSettle();

      // Upload button is now visible
      expect(find.text('📤 Upload Image'), findsOneWidget);

      // Test Upload Image
      await tester.tap(find.text('📤 Upload Image').first);
      await tester.pumpAndSettle();
      expect(find.text('🔄 Replace Image'), findsOneWidget);

      Get.closeAllSnackbars();
      await tester.pumpAndSettle();
    });

    testWidgets('Switching tabs to Results & Proof renders AdminResultsProofScreen with Malaysia 3 segments', (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 1100));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: AdminRoutes.panel,
          getPages: AdminPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Tap on Results & Proof in sidebar
      await tester.tap(find.text('Results & Proof'));
      await tester.pumpAndSettle();

      expect(find.byType(AdminResultsProofScreen), findsOneWidget);
      expect(find.text('Manage Result & Proof'), findsOneWidget);
      expect(find.text('Country Name'), findsOneWidget);

      // Verify dropdown allows country selection
      expect(find.byType(DropdownButton<String>), findsOneWidget);

      // Verify all 3 Malaysia segments are rendered with existing names
      expect(find.text('Malaysia Segments (3 Mobile App Segments)'), findsOneWidget);
      expect(find.text('Magnum, Da Ma Cai, Sports Toto, MPT'), findsWidgets);
      expect(find.text('Daily Draw Grand Dragon / 9 Lotto'), findsWidgets);
      expect(find.text('Sabah 88, Sarawak, Sandakan'), findsWidgets);

      // Verify individual upload options are provided (3 segments each have replace, delete, save)
      expect(find.text('🔄 Replace Proof'), findsWidgets);
      expect(find.text('🗑️ Delete Proof'), findsWidgets);
      expect(find.text('💾 Save Proof Image'), findsWidgets);

      // Filter by Segment 1 chip
      await tester.tap(find.text('Segment 1 • MPT / Magnum / Toto').first);
      await tester.pumpAndSettle();

      // Only Segment 1 is displayed now
      expect(find.text('Segment 1'), findsOneWidget);
      expect(find.text('Segment 2'), findsNothing);
      expect(find.text('Segment 3'), findsNothing);

      // Delete Proof for Segment 1
      await tester.tap(find.text('🗑️ Delete Proof').first);
      await tester.pumpAndSettle();

      // Upload Dropzone should now be visible for Segment 1
      expect(find.text('Upload Result Proof for Magnum, Da Ma Cai, Sports Toto, MPT'), findsOneWidget);
      expect(find.text('📤 Upload Proof Image'), findsOneWidget);

      // Re-upload Proof for Segment 1
      await tester.tap(find.text('📤 Upload Proof Image').first);
      await tester.pumpAndSettle();
      expect(find.text('🔄 Replace Proof'), findsOneWidget);

      // Save Proof Image
      final controller = Get.find<AdminController>();
      await tester.ensureVisible(find.text('💾 Save Proof Image').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('💾 Save Proof Image').first);
      await tester.pumpAndSettle();
      expect(controller.hasProofFor('Malaysia_mpt'), isTrue);

      // Switch to All Segments
      await tester.tap(find.text('All Segments (3)'));
      await tester.pumpAndSettle();
      expect(find.text('Segment 1'), findsOneWidget);
      expect(find.text('Segment 2'), findsOneWidget);
      expect(find.text('Segment 3'), findsOneWidget);

      Get.closeAllSnackbars();
      await tester.pumpAndSettle();
    });

    testWidgets('Switching tabs to Notifications renders AdminNotificationsScreen and mobile preview', (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: AdminRoutes.panel,
          getPages: AdminPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Tap on Notifications in sidebar
      await tester.tap(find.text('Notifications'));
      await tester.pumpAndSettle();

      expect(find.byType(AdminNotificationsScreen), findsOneWidget);
      expect(find.text('Create Notification'), findsOneWidget);
      expect(find.text('Mobile Notification Preview'), findsOneWidget);
      expect(find.text('Sent Notifications'), findsOneWidget);
      expect(find.text("Today's 4D Prediction"), findsWidgets);
    });

    testWidgets('Switching tabs to App Content renders AdminContentScreen with editor and sub-tabs', (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: AdminRoutes.panel,
          getPages: AdminPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Tap on App Content in sidebar
      await tester.tap(find.text('App Content'));
      await tester.pumpAndSettle();

      expect(find.byType(AdminContentScreen), findsOneWidget);
      expect(find.text('Edit Content'), findsOneWidget);
      expect(find.text('Logo / Banner'), findsOneWidget);
      expect(find.text('Content Preview'), findsOneWidget);
      expect(find.text('Terms & Conditions'), findsWidgets);
      expect(find.text('Privacy Policy'), findsWidgets);
    });

    testWidgets('Switching tabs to Settings renders AdminSettingsScreen with profile and roles', (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: AdminRoutes.panel,
          getPages: AdminPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Tap on Settings in sidebar
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      expect(find.byType(AdminSettingsScreen), findsOneWidget);
      expect(find.text('Admin Profile'), findsOneWidget);
      expect(find.text('Change Password'), findsOneWidget);
      expect(find.text('App Settings'), findsOneWidget);
      expect(find.text('Admin Access Roles'), findsOneWidget);
      expect(find.text('Super Admin'), findsOneWidget);
      expect(find.text('Content Admin'), findsOneWidget);
      expect(find.text('Notification Admin'), findsOneWidget);
      expect(find.text('Viewer'), findsOneWidget);
    });

    testWidgets('Switching tabs to Prediction Numbers renders AdminPredictionsScreen with 3D and 4D base numbers', (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: AdminRoutes.panel,
          getPages: AdminPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Tap on Prediction Numbers in sidebar
      await tester.tap(find.text('Prediction Numbers'));
      await tester.pumpAndSettle();

      expect(find.byType(AdminPredictionsScreen), findsOneWidget);
      expect(find.text('Manage Prediction Numbers'), findsOneWidget);
      // Today Focus is removed from Prediction Numbers screen
      expect(find.text("Today's Focus Number"), findsNothing);
      expect(find.text('3D Prediction Numbers'), findsOneWidget);
      expect(find.text('+ Add 3D Number'), findsOneWidget);
      expect(find.text('Base Prediction Numbers'), findsOneWidget);
      expect(find.text('+ Add Number'), findsOneWidget);

      // Verify all 3 Malaysia segments are rendered
      expect(find.text('Segment 1 • MPT / Magnum / Toto'), findsOneWidget);
      expect(find.text('Segment 2 • Grand Dragon / 9 Lotto'), findsOneWidget);
      expect(find.text('Segment 3 • Sabah 88 / Sarawak / Sandakan'), findsOneWidget);

      // Tap Segment 2
      await tester.tap(find.text('Segment 2 • Grand Dragon / 9 Lotto'));
      await tester.pumpAndSettle();

      // Base numbers should show 1234, 5678, and 3D should show 123, 567
      expect(find.text('1234'), findsWidgets);
      expect(find.text('5678'), findsWidgets);
      expect(find.text('123'), findsWidgets);
      expect(find.text('567'), findsWidgets);

      // Tap Save Draft
      final controller = Get.find<AdminController>();
      await tester.ensureVisible(find.text('💾 Save Draft'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('💾 Save Draft'));
      await tester.pumpAndSettle();
      expect(controller.predictionStatus.value, 'Draft');
      Get.closeAllSnackbars();
      await tester.pumpAndSettle();

      // Scroll to India country chip in Prediction Numbers and tap it
      await tester.ensureVisible(find.text('India').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('India').first);
      await tester.pumpAndSettle();

      // Section titles must be ABC and 4D matching mobile app
      expect(find.text('ABC'), findsWidgets);
      expect(find.text('4D'), findsWidgets);
      expect(find.text('+ Add ABC Number'), findsOneWidget);
      expect(find.text('+ Add 4D Number'), findsOneWidget);
    });
  });

  group('AdminController Prediction Management & Mobile Sync Tests', () {
    test('Manages 3 Malaysia segments independently with editable Today Focus and CRUD numbers', () async {
      final repo = Get.find<IAdminRepository>();
      final pRepo = Get.find<PredictionRepository>();
      final controller = AdminController(repository: repo, predictionRepository: pRepo);
      await controller.loadPredictions();

      // Default is Malaysia Segment 1 (mpt)
      expect(controller.selectedPredictionCountry.value, 'Malaysia');
      expect(controller.selectedMalaysiaSegment.value, 'mpt');
      expect(controller.predictionTodayFocus.value, '9087');
      expect(controller.todayFocusController.text, '9087');
      expect(controller.predictionBaseNumbers.length, 7);
      expect(controller.prediction3DNumbers.length, 7);
      expect(controller.prediction3DNumbers.first, '087');

      // Edit Today Focus Number
      controller.setTodayFocus('9999');
      expect(controller.predictionTodayFocus.value, '9999');
      expect(controller.todayFocusController.text, '9999');

      // Add a prediction 4D number
      final added = controller.addPredictionNumber('8888');
      expect(added, isTrue);
      expect(controller.predictionBaseNumbers.contains('8888'), isTrue);

      // Add a prediction 3D number
      final added3D = controller.add3DNumber('999');
      expect(added3D, isTrue);
      expect(controller.prediction3DNumbers.contains('999'), isTrue);

      // Edit a prediction number
      final edited = controller.editPredictionNumber(0, '7777');
      expect(edited, isTrue);
      expect(controller.predictionBaseNumbers[0], '7777');

      // Edit a 3D prediction number
      final edited3D = controller.edit3DNumber(0, '777');
      expect(edited3D, isTrue);
      expect(controller.prediction3DNumbers[0], '777');

      // Remove a prediction number
      final countBefore = controller.predictionBaseNumbers.length;
      controller.removePredictionNumber(0);
      expect(controller.predictionBaseNumbers.length, countBefore - 1);

      // Remove a 3D prediction number
      final count3DBefore = controller.prediction3DNumbers.length;
      controller.remove3DNumber(0);
      expect(controller.prediction3DNumbers.length, count3DBefore - 1);

      // Switch to Segment 2 (daily_draw)
      controller.onMalaysiaSegmentChanged('daily_draw');
      expect(controller.selectedMalaysiaSegment.value, 'daily_draw');
      expect(controller.predictionTodayFocus.value, '5678');
      expect(controller.todayFocusController.text, '5678');
      expect(controller.currentPredictionFocusLabel, 'GD / 9L');
      expect(controller.prediction3DNumbers.first, '123');

      // Switch to Segment 3 (east_malaysia)
      controller.onMalaysiaSegmentChanged('east_malaysia');
      expect(controller.selectedMalaysiaSegment.value, 'east_malaysia');
      expect(controller.predictionTodayFocus.value, '4321');
      expect(controller.todayFocusController.text, '4321');
      expect(controller.currentPredictionFocusLabel, 'Sabah / Sarawak / Sandakan');
      expect(controller.prediction3DNumbers.first, '432');

      // Switch back to Segment 1 - changes to Segment 1 should be preserved!
      controller.onMalaysiaSegmentChanged('mpt');
      expect(controller.predictionTodayFocus.value, '9999');
      expect(controller.predictionBaseNumbers.contains('8888'), isTrue);
      expect(controller.prediction3DNumbers.contains('999'), isTrue);

      // Publish predictions and verify sync with mobile PredictionRepository
      final published = await controller.publishPredictions();
      expect(published, isTrue);
      expect(controller.predictionStatus.value, 'Published');

      final syncedMpt = pRepo.getMptPrediction();
      expect(syncedMpt.todayFocus, '9999');
      expect(syncedMpt.baseNumbers.contains('8888'), isTrue);
      expect(syncedMpt.numbers3D?.contains('999'), isTrue);
    });

    test('Malaysia 3D Prediction Numbers validation and duplicate handling', () async {
      final repo = Get.find<IAdminRepository>();
      final pRepo = Get.find<PredictionRepository>();
      final controller = AdminController(repository: repo, predictionRepository: pRepo);
      await controller.loadPredictions();

      // Empty number validation
      expect(controller.add3DNumber(''), isFalse);
      expect(controller.validatePredictionNumber('', is3D: true), isNotNull);

      // Non-numeric validation
      expect(controller.add3DNumber('ABC'), isFalse);
      expect(controller.validatePredictionNumber('ABC', is3D: true), isNotNull);

      // Flexible digit length: 1-digit, 2-digit, 4-digit, leading zeros all accepted
      expect(controller.add3DNumber('7'), isTrue);
      expect(controller.prediction3DNumbers.contains('7'), isTrue);
      expect(controller.add3DNumber('12'), isTrue);
      expect(controller.prediction3DNumbers.contains('12'), isTrue);
      expect(controller.add3DNumber('007'), isTrue);
      expect(controller.prediction3DNumbers.contains('007'), isTrue);
      expect(controller.add3DNumber('1234'), isTrue);
      expect(controller.prediction3DNumbers.contains('1234'), isTrue);

      // Duplicate validation
      expect(controller.prediction3DNumbers.contains('087'), isTrue);
      expect(controller.add3DNumber('087'), isFalse);

      // Valid 3D addition
      expect(controller.add3DNumber('456'), isTrue);
      expect(controller.prediction3DNumbers.contains('456'), isTrue);

      // Duplicate on edit
      expect(controller.edit3DNumber(0, '456'), isFalse);

      // Valid edit
      expect(controller.edit3DNumber(controller.prediction3DNumbers.length - 1, '789'), isTrue);
      expect(controller.prediction3DNumbers.contains('789'), isTrue);
    });

    test('Validation prevents publishing empty or invalid Today Focus', () async {
      final repo = Get.find<IAdminRepository>();
      final pRepo = Get.find<PredictionRepository>();
      final controller = AdminController(repository: repo, predictionRepository: pRepo);
      await controller.loadPredictions();

      // Set empty Today Focus
      controller.todayFocusController.text = '';
      final published = await controller.publishPredictions();
      expect(published, isFalse);

      // Set non-digit Today Focus
      controller.todayFocusController.text = 'ABCD';
      final published2 = await controller.publishPredictions();
      expect(published2, isFalse);

      // Valid Today Focus
      controller.todayFocusController.text = '1234';
      final published3 = await controller.publishPredictions();
      expect(published3, isTrue);
    });
  });

  group('AdminController VIP Numbers Management & Mobile Sync Tests', () {
    test('Manages 3 Malaysia segments and 3D/4D options independently with full CRUD and validation', () async {
      final repo = Get.find<IAdminRepository>();
      final pRepo = Get.find<PredictionRepository>();
      final controller = AdminController(repository: repo, predictionRepository: pRepo);
      await controller.loadVipNumbers();

      // Default: Malaysia Segment 1 (mpt), 4D
      expect(controller.selectedVipCountry.value, 'Malaysia');
      expect(controller.selectedVipMalaysiaSegment.value, 'mpt');
      expect(controller.vipType.value, '4D');
      expect(controller.vipNumbers, containsAll(['0875', '9087', '7806']));

      // Add valid 4D number
      final added4D = controller.addVipNumber('5555');
      expect(added4D, isTrue);
      expect(controller.vipNumbers, contains('5555'));

      // Validate VIP allows flexible digit lengths (1-digit, 3-digit, leading zeros)
      final addedVipShort = controller.addVipNumber('123');
      expect(addedVipShort, isTrue);
      expect(controller.vipNumbers, contains('123'));

      final addedVipSingle = controller.addVipNumber('7');
      expect(addedVipSingle, isTrue);
      expect(controller.vipNumbers, contains('7'));

      final addedVipZeros = controller.addVipNumber('0025');
      expect(addedVipZeros, isTrue);
      expect(controller.vipNumbers, contains('0025'));

      // Non-numeric fails
      expect(controller.addVipNumber('XYZ'), isFalse);

      // Edit 4D number
      final edited4D = controller.updateVipNumber(0, '4444');
      expect(edited4D, isTrue);
      expect(controller.vipNumbers[0], '4444');

      // Delete 4D number
      final lenBefore = controller.vipNumbers.length;
      controller.removeVipNumber(0);
      expect(controller.vipNumbers.length, lenBefore - 1);

      // Switch to 3D
      controller.setVipType('3D');
      expect(controller.vipType.value, '3D');
      expect(controller.vipNumbers, containsAll(['087', '908', '780']));

      // Add valid 3D number
      final added3D = controller.addVipNumber('333');
      expect(added3D, isTrue);
      expect(controller.vipNumbers, contains('333'));

      // Validate VIP allows flexible digit length numbers (e.g. 4-digit, 1-digit, leading zeros)
      final validVip4DIn3D = controller.addVipNumber('1234');
      expect(validVip4DIn3D, isTrue);

      // Switch to Segment 2 (daily_draw)
      controller.setVipMalaysiaSegment('daily_draw');
      expect(controller.selectedVipMalaysiaSegment.value, 'daily_draw');
      expect(controller.vipType.value, '3D');
      expect(controller.vipNumbers, containsAll(['123', '567', '901']));

      // Switch to 4D for Segment 2
      controller.setVipType('4D');
      expect(controller.vipNumbers, containsAll(['1234', '5678', '9012']));

      // Switch to Segment 3 (east_malaysia)
      controller.setVipMalaysiaSegment('east_malaysia');
      expect(controller.selectedVipMalaysiaSegment.value, 'east_malaysia');
      expect(controller.vipNumbers, containsAll(['4321', '8765', '2109']));

      // Switch back to Segment 1 4D: verify edits preserved
      controller.setVipMalaysiaSegment('mpt');
      expect(controller.vipNumbers, contains('5555'));

      // Publish VIP numbers and verify sync with mobile repository
      final published = await controller.publishVip();
      expect(published, isTrue);

      final mobileVip = pRepo.getVipNumbers();
      expect(mobileVip[CountryType.malaysia], contains('5555'));
    });

    test('India VIP Numbers manages 4 categories (All Board, ABC, AB / AC / BC, 4D) and syncs with VipWatchController', () async {
      final repo = Get.find<IAdminRepository>();
      final pRepo = Get.find<PredictionRepository>();
      final controller = AdminController(repository: repo, predictionRepository: pRepo);
      await controller.loadVipNumbers();

      // Switch to India
      controller.setVipCountry('India');
      expect(controller.selectedVipCountry.value, 'India');
      expect(controller.selectedVipProvider.value, 'Dear and Kerala');

      // Default values for India VIP
      expect(controller.indiaVipAllBoard.value, '0');
      expect(controller.indiaVipAbc.value, '140');
      expect(controller.indiaVipAbAcBc.value, '10, 14, 40');
      expect(controller.indiaVip4D.value, '3140');

      // Edit India VIP values
      controller.indiaVipAllBoardController.text = '5';
      controller.indiaVipAbcController.text = '258';
      controller.indiaVipAbAcBcController.text = '25, 28, 58';
      controller.indiaVip4DController.text = '9258';

      // Register VipWatchController to test live sync
      final vipWatchController = Get.put(VipWatchController(repository: pRepo));

      // Publish India VIP
      final published = await controller.publishVip();
      expect(published, isTrue);

      // Verify sync with VipWatchController
      expect(vipWatchController.indiaAllBoard, '5');
      expect(vipWatchController.indiaAbc, '258');
      expect(vipWatchController.indiaAbAcBc, '25, 28, 58');
      expect(vipWatchController.india4D, '9258');

      // Validation fails when any India field is empty
      controller.indiaVipAllBoardController.text = '';
      final failed = await controller.publishVip();
      expect(failed, isFalse);

      Get.delete<VipWatchController>();
    });
  });

  group('AdminController Results & Proof Management & Mobile Sync Tests', () {
    test('Manages 3 Malaysia segments independently with proof image upload/preview/replace/delete/save and mobile sync', () async {
      final repo = Get.find<IAdminRepository>();
      final pRepo = Get.find<PredictionRepository>();
      final rRepo = Get.find<ResultsRepository>();
      final controller = AdminController(
        repository: repo,
        predictionRepository: pRepo,
        resultsRepository: rRepo,
      );
      await controller.loadResults();

      // Default state: Malaysia
      expect(controller.selectedResultCountry.value, 'Malaysia');

      // Verify all 3 Malaysia segments have independent default proof images
      expect(controller.hasProofFor('Malaysia_mpt'), isTrue);
      expect(controller.hasProofFor('Malaysia_daily_draw'), isTrue);
      expect(controller.hasProofFor('Malaysia_east_malaysia'), isTrue);
      expect(controller.getProofDocNameFor('Malaysia_mpt'), contains('MPT'));
      expect(controller.getProofDocNameFor('Malaysia_daily_draw'), contains('GrandDragon'));
      expect(controller.getProofDocNameFor('Malaysia_east_malaysia'), contains('Sabah'));

      // Delete Proof Image for Segment 2 (daily_draw)
      controller.deleteSegmentProof('Malaysia_daily_draw');
      expect(controller.hasProofFor('Malaysia_daily_draw'), isFalse);
      // Segment 1 and Segment 3 still have their proofs!
      expect(controller.hasProofFor('Malaysia_mpt'), isTrue);
      expect(controller.hasProofFor('Malaysia_east_malaysia'), isTrue);

      // Attempting to save with no proof image fails validation
      final saveFailed = await controller.saveSegmentProof('Malaysia_daily_draw');
      expect(saveFailed, isFalse);

      // Upload new Proof Image for Segment 2
      controller.uploadSegmentProof('Malaysia_daily_draw', docName: 'New_Grand_Dragon_Proof.png');
      expect(controller.hasProofFor('Malaysia_daily_draw'), isTrue);
      expect(controller.getProofDocNameFor('Malaysia_daily_draw'), 'New_Grand_Dragon_Proof.png');

      // Replace Proof Image for Segment 2
      controller.replaceSegmentProof('Malaysia_daily_draw', docName: 'Replaced_GD_Proof.png');
      expect(controller.getProofDocNameFor('Malaysia_daily_draw'), 'Replaced_GD_Proof.png');

      // Save Proof Image for Segment 2
      final savedDaily = await controller.saveSegmentProof('Malaysia_daily_draw');
      expect(savedDaily, isTrue);

      // Verify mobile sync
      final proofs = rRepo.getWinningProofs();
      expect(proofs.first['result'], contains('Replaced_GD_Proof.png'));

      // Switch to Singapore: retains only country name & single proof upload
      controller.setResultCountry('Singapore');
      expect(controller.selectedResultCountry.value, 'Singapore');
      expect(controller.hasProofFor('Singapore'), isTrue);

      // Switch to India: retains only country name & single proof upload
      controller.setResultCountry('India');
      expect(controller.selectedResultCountry.value, 'India');
      expect(controller.hasProofFor('India'), isTrue);
    });
  });

  group('Admin Dashboard User Activity & Filtering Tests', () {
    test('Loads dynamic dashboard and updates real-time on mobile user logins without duplicates', () async {
      final repo = Get.find<IAdminRepository>();
      final controller = AdminController(repository: repo);
      await controller.loadDashboard();

      // 1. Initial State: No static/dummy data
      expect(controller.dashboardData.value, isNotNull);
      expect(controller.dashboardData.value!.totalRegisteredUsers, 0);
      expect(controller.dashboardData.value!.todayLoggedInUsers, 0);
      expect(controller.dashboardData.value!.recentActiveUsers, 0);
      expect(controller.filteredUserActivities, isEmpty);

      // 2. First user logs in from mobile app
      final current = DateTime.now();
      final now = DateTime(current.year, current.month, current.day, 12, 0);
      controller.recordUserLogin(
        AdminUserActivityItem(
          userId: 'USR-1001',
          userName: 'Vinoth Kannan',
          email: 'vinoth@vbr.com',
          mobileNumber: '+91 98765 42120',
          registrationDate: '30 Nov 2026, 10:00 AM',
          lastLoginDateTime: '30 Nov 2026, 10:00 AM',
          lastLoginTimestamp: now.subtract(const Duration(minutes: 30)),
          accountStatus: 'Active',
        ),
      );

      expect(controller.dashboardData.value!.totalRegisteredUsers, 1);
      expect(controller.dashboardData.value!.todayLoggedInUsers, 1);
      expect(controller.dashboardData.value!.recentActiveUsers, 1);
      expect(controller.filteredUserActivities.length, 1);
      expect(controller.filteredUserActivities.first.userName, 'Vinoth Kannan');
      expect(controller.filteredUserActivities.first.accountStatus, 'Active');

      // 3. Second user registers/logs in
      controller.recordUserLogin(
        AdminUserActivityItem(
          userId: 'USR-1002',
          userName: 'Ahmad Razak',
          email: 'ahmad@vbr.com',
          mobileNumber: '+60 12-345 6789',
          registrationDate: '30 Nov 2026, 10:20 AM',
          lastLoginDateTime: '30 Nov 2026, 10:20 AM',
          lastLoginTimestamp: now.subtract(const Duration(minutes: 10)),
          accountStatus: 'Active',
        ),
      );

      expect(controller.dashboardData.value!.totalRegisteredUsers, 2);
      expect(controller.dashboardData.value!.todayLoggedInUsers, 2);
      expect(controller.filteredUserActivities.length, 2);
      // Most recently logged-in user at the top
      expect(controller.filteredUserActivities.first.userId, 'USR-1002');
      expect(controller.filteredUserActivities.first.userName, 'Ahmad Razak');

      // 4. First user logs in AGAIN: must update last login WITHOUT creating duplicate record!
      final reLoginTime = now.add(const Duration(minutes: 5));
      controller.recordUserLogin(
        AdminUserActivityItem(
          userId: 'USR-1001',
          userName: 'Vinoth Kannan',
          email: 'vinoth@vbr.com',
          mobileNumber: '+91 98765 42120',
          registrationDate: '30 Nov 2026, 10:00 AM',
          lastLoginDateTime: '30 Nov 2026, 10:35 AM',
          lastLoginTimestamp: reLoginTime,
          accountStatus: 'Active',
        ),
      );

      // Still exactly 2 users (no duplicates!)
      expect(controller.dashboardData.value!.totalRegisteredUsers, 2);
      expect(controller.filteredUserActivities.length, 2);
      // User 1 moved back to the top with updated login time
      expect(controller.filteredUserActivities.first.userId, 'USR-1001');
      expect(controller.filteredUserActivities.first.lastLoginDateTime, '30 Nov 2026, 10:35 AM');
    });

    test('Search filter filters users by ID, Name, Email, Mobile, and Status', () async {
      final repo = Get.find<IAdminRepository>();
      final controller = AdminController(repository: repo);
      await controller.loadDashboard();

      controller.recordUserLogin(
        AdminUserActivityItem(
          userId: 'USR-1001',
          userName: 'Vinoth Kannan',
          email: 'vinoth@vbr.com',
          mobileNumber: '+91 98765 42120',
          registrationDate: '30 Nov 2026, 10:00 AM',
          lastLoginDateTime: '30 Nov 2026, 10:00 AM',
          lastLoginTimestamp: DateTime.now(),
          accountStatus: 'Active',
        ),
      );
      controller.recordUserLogin(
        AdminUserActivityItem(
          userId: 'USR-1002',
          userName: 'Ahmad Razak',
          email: 'ahmad@yahoo.com',
          mobileNumber: '+60 12-345 6789',
          registrationDate: '30 Nov 2026, 10:10 AM',
          lastLoginDateTime: '30 Nov 2026, 10:10 AM',
          lastLoginTimestamp: DateTime.now().subtract(const Duration(minutes: 5)),
          accountStatus: 'Active',
        ),
      );

      // Filter by Name
      controller.setUserSearch('Vinoth');
      expect(controller.filteredUserActivities.length, 1);
      expect(controller.filteredUserActivities.first.userName, 'Vinoth Kannan');

      // Filter by User ID
      controller.setUserSearch('USR-1002');
      expect(controller.filteredUserActivities.length, 1);
      expect(controller.filteredUserActivities.first.userName, 'Ahmad Razak');

      // Filter by Email
      controller.setUserSearch('yahoo.com');
      expect(controller.filteredUserActivities.length, 1);
      expect(controller.filteredUserActivities.first.email, 'ahmad@yahoo.com');

      // Filter by Mobile Country Code
      controller.setUserSearch('+91');
      expect(controller.filteredUserActivities.length, 1);
      expect(controller.filteredUserActivities.first.mobileNumber, '+91 98765 42120');

      // Filter by Account Status
      controller.setUserSearch('Active');
      expect(controller.filteredUserActivities.length, 2);

      // Reset search
      controller.clearUserFilters();
      expect(controller.filteredUserActivities.length, 2);
    });

    test('Date filter filters users by Today, Yesterday, and Last 7 Days dynamically', () async {
      final repo = Get.find<IAdminRepository>();
      final controller = AdminController(repository: repo);
      await controller.loadDashboard();

      final now = DateTime.now();
      final todayUser = AdminUserActivityItem(
        userId: 'USR-1001',
        userName: 'User Today',
        email: 'today@vbr.com',
        mobileNumber: '+91 11111 11111',
        registrationDate: 'Today',
        lastLoginDateTime: 'Today, 10:00 AM',
        lastLoginTimestamp: now,
        accountStatus: 'Active',
      );
      final yesterdayUser = AdminUserActivityItem(
        userId: 'USR-1002',
        userName: 'User Yesterday',
        email: 'yesterday@vbr.com',
        mobileNumber: '+91 22222 22222',
        registrationDate: 'Yesterday',
        lastLoginDateTime: 'Yesterday, 10:00 AM',
        lastLoginTimestamp: now.subtract(const Duration(days: 1)),
        accountStatus: 'Active',
      );
      final weekAgoUser = AdminUserActivityItem(
        userId: 'USR-1003',
        userName: 'User Week Ago',
        email: 'week@vbr.com',
        mobileNumber: '+91 33333 33333',
        registrationDate: '4 Days Ago',
        lastLoginDateTime: '4 Days Ago, 10:00 AM',
        lastLoginTimestamp: now.subtract(const Duration(days: 4)),
        accountStatus: 'Active',
      );

      controller.recordUserLogin(todayUser);
      controller.recordUserLogin(yesterdayUser);
      controller.recordUserLogin(weekAgoUser);

      // Today
      controller.setUserDateFilter('Today');
      expect(controller.filteredUserActivities.length, 1);
      expect(controller.filteredUserActivities.first.userId, 'USR-1001');

      // Yesterday
      controller.setUserDateFilter('Yesterday');
      expect(controller.filteredUserActivities.length, 1);
      expect(controller.filteredUserActivities.first.userId, 'USR-1002');

      // Last 7 Days
      controller.setUserDateFilter('Last 7 Days');
      expect(controller.filteredUserActivities.length, 3);

      // Custom date filter (yesterday's date)
      controller.setCustomFilterDate(now.subtract(const Duration(days: 1)));
      expect(controller.filteredUserActivities.length, 1);
      expect(controller.filteredUserActivities.first.userId, 'USR-1002');

      // Clear filters
      controller.clearUserFilters();
      expect(controller.userDateFilter.value, 'All');
      expect(controller.customFilterDate.value, isNull);
      expect(controller.filteredUserActivities.length, 3);
    });
  });
}
