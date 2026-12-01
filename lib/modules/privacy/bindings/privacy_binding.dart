import 'package:get/get.dart';
import '../../../data/repositories/app_repository.dart';
import '../controllers/privacy_controller.dart';

class PrivacyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PrivacyController>(
      () => PrivacyController(repository: Get.find<AppRepository>()),
    );
  }
}

