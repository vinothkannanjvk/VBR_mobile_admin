import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/bindings/initial_binding.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/core/widgets/country_flag.dart';
import 'package:vbr/data/models/prediction_model.dart';
import 'package:vbr/data/repositories/admin_repository.dart';
import 'package:vbr/data/repositories/prediction_repository.dart';
import 'package:vbr/modules/admin/controllers/admin_controller.dart';
import 'package:vbr/modules/admin/views/screens/admin_predictions_screen.dart';
import 'package:vbr/modules/kerala_guessing/controllers/kerala_guessing_controller.dart';
import 'package:vbr/modules/kerala_guessing/views/kerala_guessing_view.dart';
import 'package:vbr/modules/mpt/controllers/mpt_controller.dart';
import 'package:vbr/modules/mpt/views/mpt_view.dart';
import 'package:vbr/modules/pool/controllers/pool_controller.dart';
import 'package:vbr/modules/pool/views/pool_view.dart';
import 'package:vbr/modules/vip_watch/controllers/vip_watch_controller.dart';
import 'package:vbr/modules/vip_watch/views/vip_watch_view.dart';

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;
    InitialBinding().dependencies();
    if (!Get.isRegistered<SessionService>()) {
      Get.put(SessionService());
    }
  });

  tearDown(() {
    Get.reset();
  });

  group('Horizontal Row-Wise Wrapping Layout', () {
    const sampleNumbers = [
      '7531',
      '7530',
      '7534',
      '7536',
      '7538',
      '7539',
      '7532',
      '7535*',
      '7537*',
    ];

    testWidgets('MptView displays 4D Base Numbers horizontally and wraps cleanly across rows', (tester) async {
      final repo = Get.find<PredictionRepository>();
      await repo.updatePrediction(const PredictionModel(
        id: 'mpt_malaysia',
        segment: 'mpt',
        country: CountryType.malaysia,
        countryName: 'Malaysia',
        date: '06 Dec 2026',
        baseNumbers: sampleNumbers,
        todayFocus: '7531*',
        focusLabel: 'MPT',
        numbers3D: ['753', '753*', '007*'],
        extra3D: '753',
      ));

      Get.put(MptController(repository: repo));

      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const GetMaterialApp(home: MptView()));
      await tester.pumpAndSettle();

      // Verify horizontal row placement for first 3 items
      final p0 = tester.getTopLeft(find.text('7531'));
      final p1 = tester.getTopLeft(find.text('7530'));
      final p2 = tester.getTopLeft(find.text('7534'));
      expect(p0.dy, equals(p1.dy));
      expect(p1.dy, equals(p2.dy));
      expect(p0.dx, lessThan(p1.dx));
      expect(p1.dx, lessThan(p2.dx));

      // Verify wrapping to subsequent rows & verbatim '*' rendering
      final p3 = tester.getTopLeft(find.text('7536'));
      final p4 = tester.getTopLeft(find.text('7538'));
      final p7 = tester.getTopLeft(find.text('7535*'));
      final p8 = tester.getTopLeft(find.text('7537*'));
      expect(p3.dy, greaterThan(p0.dy));
      expect(p3.dy, equals(p4.dy));
      expect(p3.dx, lessThan(p4.dx));
      expect(p7.dy, greaterThan(p3.dy));
      expect(p8.dy, greaterThanOrEqualTo(p7.dy));
    });

    testWidgets('PoolView displays 4D Base Numbers horizontally and wraps cleanly across rows', (tester) async {
      final repo = Get.find<PredictionRepository>();
      await repo.updatePrediction(const PredictionModel(
        id: 'singapore_pools',
        segment: 'singapore_pools',
        country: CountryType.singapore,
        countryName: 'Singapore Pools',
        date: '06 Dec 2026',
        baseNumbers: sampleNumbers,
        todayFocus: '753*',
        focusLabel: 'Singapore Pools',
        numbers3D: ['753*', '123*'],
        extra3D: '753*',
      ));

      Get.put(PoolController(repository: repo));

      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const GetMaterialApp(home: PoolView()));
      await tester.pumpAndSettle();

      final p0 = tester.getTopLeft(find.text('7531'));
      final p1 = tester.getTopLeft(find.text('7530'));
      final p2 = tester.getTopLeft(find.text('7534'));
      expect(p0.dy, equals(p1.dy));
      expect(p1.dy, equals(p2.dy));
      expect(p0.dx, lessThan(p1.dx));
      expect(p1.dx, lessThan(p2.dx));

      final pLast = tester.getTopLeft(find.text('7537*'));
      expect(pLast.dy, greaterThan(p0.dy));
    });

    testWidgets('KeralaGuessingView displays ABC and 4D numbers horizontally and wraps cleanly across rows', (tester) async {
      final repo = Get.find<PredictionRepository>();
      await repo.updatePrediction(const PredictionModel(
        id: 'kerala_dear',
        segment: 'kerala_dear',
        country: CountryType.india,
        countryName: 'India',
        date: '06 Dec 2026',
        baseNumbers: sampleNumbers,
        todayFocus: '1234*',
        focusLabel: 'Dear and Kerala',
        abcNumbers: ['192*', '345', '678*', '901', '234', '567*'],
        numbers4D: sampleNumbers,
      ));

      Get.put(KeralaGuessingController(repository: repo));

      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const GetMaterialApp(home: KeralaGuessingView()));
      await tester.pumpAndSettle();

      final abc0 = tester.getTopLeft(find.text('192*'));
      final abc1 = tester.getTopLeft(find.text('345'));
      final abc2 = tester.getTopLeft(find.text('678*'));
      expect(abc0.dy, equals(abc1.dy));
      expect(abc1.dy, equals(abc2.dy));
      expect(abc0.dx, lessThan(abc1.dx));
      expect(abc1.dx, lessThan(abc2.dx));

      final d0 = tester.getTopLeft(find.text('7531'));
      final d1 = tester.getTopLeft(find.text('7530'));
      final d2 = tester.getTopLeft(find.text('7534'));
      expect(d0.dy, equals(d1.dy));
      expect(d1.dy, equals(d2.dy));
      expect(d0.dx, lessThan(d1.dx));
      expect(d1.dx, lessThan(d2.dx));

      final dLast = tester.getTopLeft(find.text('7537*'));
      expect(dLast.dy, greaterThan(d0.dy));
    });
  });

  group('Asterisk (*) Input, Validation, Persistence & Display', () {
    test('AdminController accepts digits and * while preserving leading zeros and rejecting invalid inputs', () async {
      final predRepo = Get.find<PredictionRepository>();
      final adminRepo = AdminRepository();
      Get.put<IAdminRepository>(adminRepo);
      final adminCtrl = Get.put(AdminController(
        repository: adminRepo,
        predictionRepository: predRepo,
      ));
      await adminCtrl.loadPredictions();
      await adminCtrl.loadVipNumbers();

      // Valid asterisk values including mid-asterisk and leading zero with asterisk
      for (final valid in ['753*', '7531*', '12*34', '0123*', '1234*', '0025*', '*99']) {
        expect(adminCtrl.validatePredictionNumber(valid), isNull, reason: 'Failed for $valid');
        expect(adminCtrl.validateVipNumber(valid), isNull, reason: 'VIP failed for $valid');
        expect(adminCtrl.validateTodayFocus(valid), isNull, reason: 'Focus failed for $valid');
      }
      expect(adminCtrl.validateTodayFocus('753*, 12*34, 0123*'), isNull);

      // Invalid values rejected
      for (final invalid in ['', '***', 'ABC', '753-', '12 34']) {
        expect(adminCtrl.validatePredictionNumber(invalid), isNotNull, reason: 'Should reject $invalid');
        expect(adminCtrl.validateVipNumber(invalid), isNotNull, reason: 'VIP should reject $invalid');
        expect(adminCtrl.validateTodayFocus(invalid), isNotNull, reason: 'Focus should reject $invalid');
      }

      // Add/edit operations preserve '*' and leading zeros
      adminCtrl.predictionBaseNumbers.clear();
      adminCtrl.prediction3DNumbers.clear();
      adminCtrl.predictionAbcNumbers.clear();
      adminCtrl.prediction4DNumbers.clear();

      expect(adminCtrl.addPredictionNumber('0025*'), isTrue);
      expect(adminCtrl.addPredictionNumber('7531*'), isTrue);
      expect(adminCtrl.editPredictionNumber(1, '7539*'), isTrue);
      expect(adminCtrl.predictionBaseNumbers, equals(['0025*', '7539*']));

      expect(adminCtrl.add3DNumber('753*'), isTrue);
      expect(adminCtrl.edit3DNumber(0, '007*'), isTrue);
      expect(adminCtrl.prediction3DNumbers, equals(['007*']));

      expect(adminCtrl.addAbcNumber('123*'), isTrue);
      expect(adminCtrl.editAbcNumber(0, '456*'), isTrue);
      expect(adminCtrl.predictionAbcNumbers, equals(['456*']));

      expect(adminCtrl.add4DNumber('1234*'), isTrue);
      expect(adminCtrl.edit4DNumber(0, '5678*'), isTrue);
      expect(adminCtrl.prediction4DNumbers, equals(['5678*']));

      // VIP India & Malaysia sync with '*'
      final mptCtrl = Get.put(MptController(repository: predRepo));
      final vipCtrl = Get.put(VipWatchController(repository: predRepo));

      adminCtrl.setPredictionCountry('Malaysia');
      adminCtrl.setPredictionMalaysiaSegment('mpt');
      adminCtrl.todayFocusController.text = '7531*';
      expect(await adminCtrl.publishPredictions(), isTrue);

      adminCtrl.setVipCountry('Malaysia');
      adminCtrl.setVipMalaysiaSegment('mpt');
      adminCtrl.vipTodayFocusController.text = '0025*';
      expect(await adminCtrl.publishVip(), isTrue);

      await mptCtrl.refreshPrediction();
      expect(mptCtrl.baseNumbersList, equals(['0025*', '7539*']));
      expect(mptCtrl.numbers3DList, equals(['007*']));
      expect(vipCtrl.todayFocusNumber, equals('0025*'));
    });

    testWidgets('AdminPredictionsScreen dialog allows TextInputType.text and submits asterisk number', (tester) async {
      final predRepo = Get.find<PredictionRepository>();
      final adminRepo = AdminRepository();
      Get.put<IAdminRepository>(adminRepo);
      final adminCtrl = Get.put(AdminController(
        repository: adminRepo,
        predictionRepository: predRepo,
      ));
      await adminCtrl.loadPredictions();

      await tester.binding.setSurfaceSize(const Size(1200, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(GetMaterialApp(
        home: Scaffold(body: AdminPredictionsScreen(controller: adminCtrl)),
      ));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('+ Add Number'));
      await tester.tap(find.text('+ Add Number'));
      await tester.pumpAndSettle();

      final dialogField = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      final fieldFinder = dialogField.evaluate().isNotEmpty
          ? dialogField
          : find.byType(TextField).last;

      final textFieldWidget = tester.widget<TextField>(fieldFinder);
      expect(textFieldWidget.keyboardType, equals(TextInputType.text));

      await tester.enterText(fieldFinder, '7535*');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(adminCtrl.predictionBaseNumbers.contains('7535*'), isTrue);
    });

    testWidgets('VipWatchView displays India VIP asterisk numbers verbatim', (tester) async {
      final repo = Get.find<PredictionRepository>();
      Get.find<SessionService>().updateSelectedCountry('india');

      final vipCtrl = Get.put(VipWatchController(repository: repo));
      vipCtrl.setIndiaVipNumbers(
        allBoard: '7*',
        abc: '140*',
        abAcBc: '10*, 14*, 40*',
        d4: '3140*',
      );

      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const GetMaterialApp(home: VipWatchView()));
      await tester.pumpAndSettle();

      expect(find.text('7*'), findsOneWidget);
      expect(find.text('140*'), findsOneWidget);
      expect(find.text('10*, 14*, 40*'), findsOneWidget);
      expect(find.text('3140*'), findsOneWidget);
    });
  });
}
