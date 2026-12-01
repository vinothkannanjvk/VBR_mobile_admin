import 'package:get/get.dart';
import '../../../data/repositories/app_repository.dart';
import '../controllers/terms_controller.dart';

class TermsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TermsController>(
      () => TermsController(repository: Get.find<AppRepository>()),
    );
  }
}

