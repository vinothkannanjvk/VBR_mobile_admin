import 'package:get/get.dart';
import '../../../core/services/ad_service.dart';
import '../../../data/repositories/prediction_repository.dart';
import '../controllers/pool_controller.dart';

class PoolBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PoolController>(
      () => PoolController(
        repository: Get.find<PredictionRepository>(),
        adService: Get.isRegistered<IAdService>()
            ? Get.find<IAdService>()
            : (Get.isRegistered<AdService>() ? Get.find<AdService>() : null),
      ),
    );
  }
}
