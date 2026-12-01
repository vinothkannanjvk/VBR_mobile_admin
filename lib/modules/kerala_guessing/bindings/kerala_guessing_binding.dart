import 'package:get/get.dart';
import '../../../core/services/ad_service.dart';
import '../../../data/repositories/prediction_repository.dart';
import '../controllers/kerala_guessing_controller.dart';

class KeralaGuessingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<KeralaGuessingController>(
      () => KeralaGuessingController(
        repository: Get.find<PredictionRepository>(),
        adService: Get.isRegistered<IAdService>()
            ? Get.find<IAdService>()
            : (Get.isRegistered<AdService>() ? Get.find<AdService>() : null),
      ),
    );
  }
}
