import 'package:get/get.dart';
import '../controllers/india_home_controller.dart';

class IndiaHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<IndiaHomeController>(() => IndiaHomeController());
  }
}

