import 'package:get/get.dart';
import '../../../core/services/ad_service.dart';
import '../../../data/repositories/admin_repository.dart';
import '../../../data/repositories/prediction_repository.dart';
import '../controllers/vip_watch_controller.dart';

class VipWatchBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<VipWatchController>()) {
      final args = Get.arguments;
      final params = Map<String, String?>.from(Get.parameters);
      Future.microtask(() {
        if (Get.isRegistered<VipWatchController>()) {
          Get.find<VipWatchController>().syncFromNavigationArguments(
            args: args,
            parameters: params,
          );
        }
      });
      return;
    }
    Get.lazyPut<VipWatchController>(
      () => VipWatchController(
        repository: Get.find<PredictionRepository>(),
        adminRepository: Get.isRegistered<IAdminRepository>() ? Get.find<IAdminRepository>() : null,
        adService: Get.isRegistered<IAdService>()
            ? Get.find<IAdService>()
            : (Get.isRegistered<AdService>() ? Get.find<AdService>() : null),
      ),
    );
  }
}
