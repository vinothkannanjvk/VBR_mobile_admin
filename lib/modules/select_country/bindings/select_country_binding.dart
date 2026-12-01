import 'package:get/get.dart';
import '../../../core/services/ad_service.dart';
import '../controllers/select_country_controller.dart';

class SelectCountryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SelectCountryController>(
      () => SelectCountryController(
        adService: Get.isRegistered<IAdService>()
            ? Get.find<IAdService>()
            : (Get.isRegistered<AdService>() ? Get.find<AdService>() : null),
      ),
    );
  }
}
