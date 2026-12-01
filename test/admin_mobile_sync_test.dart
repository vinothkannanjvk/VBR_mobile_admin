import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/core/widgets/country_flag.dart';
import 'package:vbr/data/models/admin_model.dart';
import 'package:vbr/data/providers/prediction_provider.dart';
import 'package:vbr/data/repositories/admin_repository.dart';
import 'package:vbr/data/repositories/prediction_repository.dart';
import 'package:vbr/modules/admin/controllers/admin_controller.dart';
import 'package:vbr/modules/kerala_guessing/controllers/kerala_guessing_controller.dart';
import 'package:vbr/modules/mpt/controllers/mpt_controller.dart';
import 'package:vbr/modules/pool/controllers/pool_controller.dart';
import 'package:vbr/modules/vip_watch/controllers/vip_watch_controller.dart';

void main() {
  late PredictionProvider predictionProvider;
  late PredictionRepository predictionRepository;
  late AdminRepository adminRepository;
  late AdminController adminController;

  setUp(() {
    Get.reset();
    predictionProvider = PredictionProvider();
    predictionRepository = PredictionRepository(provider: predictionProvider);
    adminRepository = AdminRepository();

    Get.put<PredictionRepository>(predictionRepository);
    Get.put<IAdminRepository>(adminRepository);
    Get.put<SessionService>(SessionService());

    adminController = AdminController(
      repository: adminRepository,
      predictionRepository: predictionRepository,
    );
    Get.put<AdminController>(adminController);
  });

  tearDown(() {
    Get.reset();
  });

  group('Admin to Mobile App Dynamic Data Synchronization Tests', () {
    test('1. Malaysia Prediction Numbers sync dynamically from Admin to MptController', () async {
      final mptCtrl = MptController(repository: predictionRepository);
      Get.put<MptController>(mptCtrl);
      mptCtrl.onInit();

      // Verify initial state has no hardcoded static data
      expect(mptCtrl.prediction.value.baseNumbers, isEmpty);
      expect(mptCtrl.number3D, isEmpty);

      // Admin updates Malaysia MPT predictions
      adminController.setPredictionCountry('Malaysia');
      adminController.setPredictionMalaysiaSegment('mpt');

      // Add a custom 4D number and 3D number
      adminController.addPredictionNumber('8888');
      adminController.add3DNumber('888');

      final success = await adminController.publishPredictions();
      expect(success, isTrue);

      // Verify MptController dynamically reflects the changes without restart
      await mptCtrl.refreshPrediction();
      expect(mptCtrl.prediction.value.baseNumbers, contains('8888'));
      expect(mptCtrl.prediction.value.numbers3D, contains('888'));
    });

    test('2. Malaysia VIP Today Focus Number syncs dynamically from Admin to VipWatchController', () async {
      final vipCtrl = VipWatchController(
        repository: predictionRepository,
        adminRepository: adminRepository,
      );
      Get.put<VipWatchController>(vipCtrl);
      vipCtrl.onInit();

      // Admin selects Malaysia Segment 1 (MPT) and updates Today Focus to 7788
      adminController.setVipCountry('Malaysia');
      adminController.setVipMalaysiaSegment('mpt');
      adminController.vipTodayFocusController.text = '7788';

      final success = await adminController.publishVip();
      expect(success, isTrue);

      // Verify VipWatchController reflects updated focus number
      vipCtrl.setSegment('mpt');
      await vipCtrl.loadVipData();
      expect(vipCtrl.todayFocusNumber, '7788');
    });

    test('3. Singapore VIP Today Focus syncs dynamically to VipWatchController and PoolController', () async {
      final poolCtrl = PoolController(repository: predictionRepository);
      Get.put<PoolController>(poolCtrl);
      poolCtrl.onInit();

      final vipCtrl = VipWatchController(
        repository: predictionRepository,
        adminRepository: adminRepository,
      );
      Get.put<VipWatchController>(vipCtrl);
      vipCtrl.onInit();

      // Admin selects Singapore and updates Today Focus to 6655
      adminController.setVipCountry('Singapore');
      adminController.vipTodayFocusController.text = '6655';

      final success = await adminController.publishVip();
      expect(success, isTrue);

      // Verify VipWatchController for Singapore reflects 6655
      vipCtrl.setCountry(CountryType.singapore);
      await vipCtrl.loadVipData();
      expect(vipCtrl.todayFocusNumber, '6655');

      // Verify PoolController reflects 6655
      await poolCtrl.refreshPrediction();
      expect(poolCtrl.prediction.value.todayFocus, '6655');
    });

    test('4. India VIP 4 Categories sync dynamically from Admin to VipWatchController', () async {
      final vipCtrl = VipWatchController(
        repository: predictionRepository,
        adminRepository: adminRepository,
      );
      Get.put<VipWatchController>(vipCtrl);
      vipCtrl.onInit();

      // Admin updates India VIP 4 categories
      adminController.setVipCountry('India');
      adminController.indiaVipAllBoardController.text = '7';
      adminController.indiaVipAbcController.text = '999';
      adminController.indiaVipAbAcBcController.text = '79, 97, 99';
      adminController.indiaVip4DController.text = '7999';

      final success = await adminController.publishVip();
      expect(success, isTrue);

      // Switch VipWatchController to India
      vipCtrl.setCountry(CountryType.india);
      await vipCtrl.loadVipData();

      expect(vipCtrl.indiaAllBoard, '7');
      expect(vipCtrl.indiaAbc, '999');
      expect(vipCtrl.indiaAbAcBc, '79, 97, 99');
      expect(vipCtrl.india4D, '7999');
    });

    test('5. India Prediction ABC and 4D sync dynamically to KeralaGuessingController', () async {
      final keralaCtrl = KeralaGuessingController(repository: predictionRepository);
      Get.put<KeralaGuessingController>(keralaCtrl);
      keralaCtrl.onInit();

      // Admin updates India predictions
      adminController.setPredictionCountry('India');
      adminController.addAbcNumber('333');
      adminController.add4DNumber('3333');

      final success = await adminController.publishPredictions();
      expect(success, isTrue);

      // Verify KeralaGuessingController dynamically has the new numbers
      await keralaCtrl.refreshPrediction();
      expect(keralaCtrl.prediction.value.abcNumbers, contains('333'));
      expect(keralaCtrl.prediction.value.numbers4D, contains('3333'));
    });

    test('6. AdminVipItem JSON serialization preserves all VIP fields', () {
      const item = AdminVipItem(
        id: 'vip-test-1',
        country: 'India',
        countryType: CountryType.india,
        provider: 'Dear and Kerala',
        segment: 'kerala_dear',
        date: '28 Nov 2026',
        numbers: ['7', '999', '79, 97, 99', '7999'],
        status: 'Published',
        todayFocus: '7999',
        allBoard: '7',
        abc: '999',
        abAcBc: '79, 97, 99',
        d4: '7999',
      );

      final json = item.toJson();
      expect(json['todayFocus'], '7999');
      expect(json['allBoard'], '7');
      expect(json['abc'], '999');
      expect(json['abAcBc'], '79, 97, 99');
      expect(json['d4'], '7999');

      final deserialized = AdminVipItem.fromJson(json);
      expect(deserialized.todayFocus, '7999');
      expect(deserialized.allBoard, '7');
      expect(deserialized.abc, '999');
      expect(deserialized.abAcBc, '79, 97, 99');
      expect(deserialized.d4, '7999');
      expect(deserialized.countryType, CountryType.india);
    });
  });
}
