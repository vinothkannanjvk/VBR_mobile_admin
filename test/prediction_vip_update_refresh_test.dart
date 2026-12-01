import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/core/widgets/country_flag.dart';
import 'package:vbr/data/providers/prediction_provider.dart';
import 'package:vbr/data/repositories/admin_repository.dart';
import 'package:vbr/data/repositories/prediction_repository.dart';
import 'package:vbr/modules/admin/controllers/admin_controller.dart';
import 'package:vbr/modules/kerala_guessing/controllers/kerala_guessing_controller.dart';
import 'package:vbr/modules/mpt/controllers/mpt_controller.dart';
import 'package:vbr/modules/vip_watch/controllers/vip_watch_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AdminRepository adminRepository;
  late PredictionProvider predictionProvider;
  late PredictionRepository predictionRepository;
  late AdminController adminController;

  setUp(() {
    Get.testMode = true;
    predictionProvider = PredictionProvider();
    predictionRepository = PredictionRepository(provider: predictionProvider);
    adminRepository = AdminRepository();

    adminController = AdminController(
      repository: adminRepository,
      predictionRepository: predictionRepository,
    );
    Get.put<AdminController>(adminController);
  });

  tearDown(() {
    Get.reset();
  });

  group('Prediction Numbers and VIP Numbers Update, Refresh & Field Clearing Tests', () {
    test('1. Adding 3D and 4D prediction numbers appends without removing existing, refreshes list and updates mobile app', () async {
      await adminController.loadPredictions();
      adminController.setPredictionCountry('Malaysia');
      adminController.setPredictionMalaysiaSegment('mpt');

      final initial3DCount = adminController.prediction3DNumbers.length;
      final initialBaseCount = adminController.predictionBaseNumbers.length;
      expect(initial3DCount, greaterThan(0));
      expect(initialBaseCount, greaterThan(0));

      // Add a new 3D number and a new 4D number
      final add3DSuccess = adminController.add3DNumber('456');
      expect(add3DSuccess, isTrue);
      expect(adminController.prediction3DNumbers, contains('456'));

      final add4DSuccess = adminController.addPredictionNumber('9999');
      expect(add4DSuccess, isTrue);
      expect(adminController.predictionBaseNumbers, contains('9999'));

      // Ensure previous numbers were NOT removed
      expect(adminController.prediction3DNumbers.length, equals(initial3DCount + 1));
      expect(adminController.predictionBaseNumbers.length, equals(initialBaseCount + 1));

      // Click Update & Publish Predictions
      final publishSuccess = await adminController.publishPredictions();
      expect(publishSuccess, isTrue);

      // Verify immediate refresh in upper section
      expect(adminController.prediction3DNumbers, contains('456'));
      expect(adminController.predictionBaseNumbers, contains('9999'));

      // Verify persistence across reload (simulating browser reload / reopening page)
      await adminController.loadPredictions();
      expect(adminController.prediction3DNumbers, contains('456'));
      expect(adminController.predictionBaseNumbers, contains('9999'));

      // Verify mobile app MptController dynamic update
      final mptCtrl = MptController(repository: predictionRepository);
      Get.put<MptController>(mptCtrl);
      mptCtrl.onInit();
      await mptCtrl.refreshPrediction();
      expect(mptCtrl.prediction.value.baseNumbers, contains('9999'));
      expect(mptCtrl.prediction.value.numbers3D, contains('456'));
    });

    test('2. VIP Numbers: input fields clear after successful update, list appends without removing previous items and syncs to mobile', () async {
      await adminController.loadVipNumbers();
      final initialCount = adminController.vipList.length;

      // Select Malaysia Segment 1 and enter a new Today Focus number
      adminController.setVipCountry('Malaysia');
      adminController.setVipMalaysiaSegment('mpt');
      adminController.vipTodayFocusController.text = '3344';

      final publishSuccess = await adminController.publishVip();
      expect(publishSuccess, isTrue);

      // Verify input field is cleared after successful update
      expect(adminController.vipTodayFocusController.text, isEmpty);

      // Verify newly added number is prepended/appended without removing previous items
      expect(adminController.vipList.length, equals(initialCount + 1));
      expect(adminController.vipList.first.todayFocus, '3344');

      // Verify persistence across reload (browser refresh)
      await adminController.loadVipNumbers();
      expect(adminController.vipList.any((item) => item.todayFocus == '3344'), isTrue);

      // Verify mobile VipWatchController reflects the updated number
      final vipCtrl = VipWatchController(
        repository: predictionRepository,
        adminRepository: adminRepository,
      );
      Get.put<VipWatchController>(vipCtrl);
      vipCtrl.onInit();
      vipCtrl.setSegment('mpt');
      await vipCtrl.loadVipData();
      expect(vipCtrl.todayFocusNumber, '3344');
    });

    test('3. India VIP Numbers: all 4 category fields clear after update, append to updates list and sync to mobile', () async {
      adminController.setVipCountry('India');
      adminController.indiaVipAllBoardController.text = '5';
      adminController.indiaVipAbcController.text = '888';
      adminController.indiaVipAbAcBcController.text = '58, 85, 88';
      adminController.indiaVip4DController.text = '5888';

      final publishSuccess = await adminController.publishVip();
      expect(publishSuccess, isTrue);

      // Verify all 4 input fields are cleared
      expect(adminController.indiaVipAllBoardController.text, isEmpty);
      expect(adminController.indiaVipAbcController.text, isEmpty);
      expect(adminController.indiaVipAbAcBcController.text, isEmpty);
      expect(adminController.indiaVip4DController.text, isEmpty);

      // Verify VipWatchController for India gets the new values
      final vipCtrl = VipWatchController(
        repository: predictionRepository,
        adminRepository: adminRepository,
      );
      Get.put<VipWatchController>(vipCtrl);
      vipCtrl.onInit();
      vipCtrl.setCountry(CountryType.india);
      await vipCtrl.loadVipData();

      expect(vipCtrl.indiaAllBoard, '5');
      expect(vipCtrl.indiaAbc, '888');
      expect(vipCtrl.indiaAbAcBc, '58, 85, 88');
      expect(vipCtrl.india4D, '5888');
    });

    test('4. India Prediction Numbers (ABC & 4D) add, publish, refresh and reflect in KeralaGuessingController', () async {
      await adminController.loadPredictions();
      adminController.setPredictionCountry('India');

      // Add ABC (3D) and 4D numbers
      final addAbcSuccess = adminController.addAbcNumber('777');
      expect(addAbcSuccess, isTrue);
      expect(adminController.predictionAbcNumbers, contains('777'));

      final add4DSuccess = adminController.add4DNumber('7777');
      expect(add4DSuccess, isTrue);
      expect(adminController.prediction4DNumbers, contains('7777'));

      final publishSuccess = await adminController.publishPredictions();
      expect(publishSuccess, isTrue);

      // Verify upper section numbers refreshed
      expect(adminController.predictionAbcNumbers, contains('777'));
      expect(adminController.prediction4DNumbers, contains('7777'));

      // Verify mobile KeralaGuessingController receives them
      final kgCtrl = KeralaGuessingController(repository: predictionRepository);
      Get.put<KeralaGuessingController>(kgCtrl);
      kgCtrl.onInit();
      await kgCtrl.refreshPrediction();

      expect(kgCtrl.prediction.value.abcNumbers, contains('777'));
      expect(kgCtrl.prediction.value.numbers4D, contains('7777'));
    });
  });
}
