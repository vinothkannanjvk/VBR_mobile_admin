import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/core/services/admin_session_service.dart';
import 'package:vbr/core/services/api_service.dart';
import 'package:vbr/core/services/session_storage_interface.dart';
import 'package:vbr/core/widgets/country_flag.dart';
import 'package:vbr/data/models/admin_model.dart';
import 'package:vbr/data/providers/prediction_provider.dart';
import 'package:vbr/data/repositories/admin_repository.dart';
import 'package:vbr/data/repositories/prediction_repository.dart';
import 'package:vbr/modules/admin/controllers/admin_controller.dart';
import 'package:vbr/modules/mpt/controllers/mpt_controller.dart';
import 'package:vbr/modules/vip_watch/controllers/vip_watch_controller.dart';

class _DelayedStorage extends MemorySessionStorage {
  @override
  Future<String?> read(String key) async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return super.read(key);
  }
}

class _FailingVipRepository extends AdminRepository {
  @override
  Future<AdminVipItem> saveVipNumbers(AdminVipItem item) async {
    throw Exception('Unauthorized');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late IAdminRepository adminRepository;
  late PredictionProvider predictionProvider;
  late PredictionRepository predictionRepository;
  late AdminController controller;

  setUp(() async {
    Get.testMode = true;
    predictionProvider = PredictionProvider();
    predictionRepository = PredictionRepository(provider: predictionProvider);
    adminRepository = AdminRepository();
    Get.put<IAdminRepository>(adminRepository);
    Get.put<PredictionRepository>(predictionRepository);

    controller = AdminController(
      repository: adminRepository,
      predictionRepository: predictionRepository,
    );
    Get.put<AdminController>(controller);
    await controller.loadPredictions();
    await controller.loadVipNumbers();
  });

  tearDown(() {
    Get.reset();
  });

  group('Flexible Validation & Unlimited 3D/4D Tests', () {
    test('1. Allows 1-digit numbers and preserves leading zeros in Prediction Numbers', () {
      // 1-digit prediction number
      expect(controller.validatePredictionNumber('7'), isNull);
      expect(controller.addPredictionNumber('7'), isTrue);
      expect(controller.predictionBaseNumbers.contains('7'), isTrue);

      // Leading zeros: '007' and '0025'
      expect(controller.validatePredictionNumber('007'), isNull);
      expect(controller.addPredictionNumber('007'), isTrue);
      expect(controller.predictionBaseNumbers.contains('007'), isTrue);

      expect(controller.validatePredictionNumber('0025'), isNull);
      expect(controller.addPredictionNumber('0025'), isTrue);
      expect(controller.predictionBaseNumbers.contains('0025'), isTrue);

      // Non-numeric rejected
      expect(controller.validatePredictionNumber('ABC'), isNotNull);
      expect(controller.addPredictionNumber('ABC'), isFalse);

      // Empty rejected
      expect(controller.validatePredictionNumber(''), isNotNull);
      expect(controller.addPredictionNumber(''), isFalse);
    });

    test('2. Allows unlimited 3D numbers with identical Add, Edit, Delete, Update as 4D', () {
      controller.prediction3DNumbers.clear();
      expect(controller.prediction3DNumbers.isEmpty, isTrue);

      // Add unlimited numbers of varying lengths and with leading zeros
      final test3DNumbers = ['7', '07', '007', '782', '0025', '12345'];
      for (final num in test3DNumbers) {
        expect(controller.add3DNumber(num), isTrue);
      }
      expect(controller.prediction3DNumbers.length, test3DNumbers.length);
      expect(controller.prediction3DNumbers, containsAll(test3DNumbers));

      // Verify leading zero preservation
      expect(controller.prediction3DNumbers.contains('007'), isTrue);
      expect(controller.prediction3DNumbers.contains('0025'), isTrue);
      expect(controller.prediction3DNumbers.contains('07'), isTrue);

      // Edit 3D number
      final editIdx = controller.prediction3DNumbers.indexOf('782');
      expect(controller.edit3DNumber(editIdx, '999'), isTrue);
      expect(controller.prediction3DNumbers[editIdx], '999');

      // Edit with leading zeros
      expect(controller.edit3DNumber(editIdx, '009'), isTrue);
      expect(controller.prediction3DNumbers[editIdx], '009');

      // Delete 3D number
      final countBefore = controller.prediction3DNumbers.length;
      controller.remove3DNumber(editIdx);
      expect(controller.prediction3DNumbers.length, countBefore - 1);
      expect(controller.prediction3DNumbers.contains('009'), isFalse);
    });

    test('3. Allows flexible digit length and preserves leading zeros in VIP Numbers', () {
      controller.vipNumbers.clear();

      // 1-digit VIP number
      expect(controller.validateVipNumber('5'), isNull);
      expect(controller.addVipNumber('5'), isTrue);
      expect(controller.vipNumbers.contains('5'), isTrue);

      // Leading zeros: '007', '0025'
      expect(controller.validateVipNumber('007'), isNull);
      expect(controller.addVipNumber('007'), isTrue);
      expect(controller.vipNumbers.contains('007'), isTrue);

      expect(controller.validateVipNumber('0025'), isNull);
      expect(controller.addVipNumber('0025'), isTrue);
      expect(controller.vipNumbers.contains('0025'), isTrue);

      // Edit VIP number preserving leading zeros
      expect(controller.updateVipNumber(0, '001'), isTrue);
      expect(controller.vipNumbers[0], '001');

      // Delete VIP number
      controller.removeVipNumber(0);
      expect(controller.vipNumbers.contains('001'), isFalse);

      // Non-numeric rejected
      expect(controller.validateVipNumber('XYZ'), isNotNull);
      expect(controller.addVipNumber('XYZ'), isFalse);

      // Empty rejected
      expect(controller.validateVipNumber(''), isNotNull);
      expect(controller.addVipNumber(''), isFalse);
    });

    test('4. Today Focus validation allows 1-digit, leading zeros, and any digit length', () {
      expect(controller.validateTodayFocus('7'), isNull);
      expect(controller.validateTodayFocus('07'), isNull);
      expect(controller.validateTodayFocus('007'), isNull);
      expect(controller.validateTodayFocus('0025'), isNull);
      expect(controller.validateTodayFocus('9087'), isNull);

      // Non-numeric and empty rejected
      expect(controller.validateTodayFocus('ABCD'), isNotNull);
      expect(controller.validateTodayFocus(''), isNotNull);
    });

    test('5. Singapore segment supports unlimited 3D numbers and syncs dynamically', () async {
      controller.setPredictionCountry('Singapore');
      expect(controller.selectedPredictionCountry.value, 'Singapore');

      // Add flexible numbers to Singapore 3D
      controller.prediction3DNumbers.clear();
      expect(controller.add3DNumber('007'), isTrue);
      expect(controller.add3DNumber('087'), isTrue);
      expect(controller.add3DNumber('908'), isTrue);

      final published = await controller.publishPredictions();
      expect(published, isTrue);

      final updatedModel = controller.predictionsBySegment['singapore_pools']!;
      expect(updatedModel.numbers3D, containsAll(['007', '087', '908']));
      expect(updatedModel.extra3D, '007');
    });

    test('6. Dynamic synchronization to mobile controllers preserves leading zeros', () async {
      final mptCtrl = MptController(repository: predictionRepository);
      Get.put<MptController>(mptCtrl);
      mptCtrl.onInit();

      final vipCtrl = VipWatchController(repository: predictionRepository);
      Get.put<VipWatchController>(vipCtrl);
      vipCtrl.onInit();

      // Admin publishes leading-zero prediction and VIP numbers
      controller.setPredictionCountry('Malaysia');
      controller.setPredictionMalaysiaSegment('mpt');
      controller.predictionBaseNumbers.clear();
      controller.prediction3DNumbers.clear();
      controller.addPredictionNumber('0025');
      controller.add3DNumber('007');
      controller.todayFocusController.text = '0088';

      final pubPred = await controller.publishPredictions();
      expect(pubPred, isTrue);

      controller.selectedVipCountry.value = 'Malaysia';
      controller.selectedVipMalaysiaSegment.value = 'mpt';
      controller.vipTodayFocusController.text = '0088';
      controller.vipNumbers.clear();
      controller.addVipNumber('007');

      final pubVip = await controller.publishVip();
      expect(pubVip, isTrue);

      // Verify mobile reflections
      await mptCtrl.refreshPrediction();
      expect(mptCtrl.prediction.value.baseNumbers, contains('0025'));
      expect(mptCtrl.prediction.value.numbers3D, contains('007'));
      expect(mptCtrl.number3D, '007');

      expect(vipCtrl.todayFocusNumber, '0088');
    });

    test('7. Session restore race, 401 message formatting, editVipItem & publishVip failure handling', () async {
      // Concurrent restoreAdminSession calls must both await the same storage read
      final delayed = _DelayedStorage();
      await delayed.write('admin_is_logged_in', 'true');
      await delayed.write('admin_access_token', 'tok_123');
      await delayed.write('admin_refresh_token', 'ref_456');

      final session = AdminSessionService(storage: delayed);
      final results = await Future.wait([
        session.restoreAdminSession(),
        session.restoreAdminSession(),
      ]);
      expect(results, [true, true]);
      expect(session.accessToken.value, 'tok_123');
      expect(session.refreshToken.value, 'ref_456');

      // 401 error helper gives actionable message
      expect(
        ApiService.extractErrorMessage({'message': 'Unauthorized'}, 'Fallback', statusCode: 401),
        contains('session expired'),
      );

      // editVipItem on Singapore does not corrupt Malaysia segment
      controller.setVipCountry('Malaysia');
      controller.setVipMalaysiaSegment('east_malaysia');
      controller.editVipItem(const AdminVipItem(
        id: 'sg1',
        country: 'Singapore',
        countryType: CountryType.singapore,
        provider: 'Singapore 4D',
        segment: 'singapore_pools',
        date: '05 Dec 2026',
        numbers: ['5192', '3614'],
        status: 'Published',
        type: 'Focus',
        todayFocus: '5192',
      ));
      expect(controller.selectedVipMalaysiaSegment.value, 'east_malaysia');

      // publishVip returns false if repository throws
      final failingCtrl = AdminController(repository: _FailingVipRepository());
      await failingCtrl.loadVipNumbers();
      failingCtrl.vipTodayFocusController.text = '9087';
      final ok = await failingCtrl.publishVip();
      expect(ok, isFalse);
    });
  });
}
