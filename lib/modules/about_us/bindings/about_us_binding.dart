import 'package:get/get.dart';
import '../../../data/repositories/app_repository.dart';
import '../controllers/about_us_controller.dart';

class AboutUsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AboutUsController>(
      () => AboutUsController(repository: Get.find<AppRepository>()),
    );
  }
}

