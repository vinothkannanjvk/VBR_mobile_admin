import 'package:get/get.dart';
import '../../../core/services/ad_service.dart';
import '../../../data/repositories/prediction_repository.dart';
import '../controllers/mpt_controller.dart';

class MptBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<MptController>()) {
      final args = Get.arguments;
      Future.microtask(() {
        if (Get.isRegistered<MptController>()) {
          Get.find<MptController>().syncFromNavigationArguments(args: args);
        }
      });
      return;
    }
    Get.lazyPut<MptController>(
      () => MptController(
        repository: Get.find<PredictionRepository>(),
        adService: Get.isRegistered<IAdService>()
            ? Get.find<IAdService>()
            : (Get.isRegistered<AdService>() ? Get.find<AdService>() : null),
      ),
    );
  }
}
