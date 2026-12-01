import 'package:get/get.dart';
import '../controllers/country_home_controller.dart';

class CountryHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CountryHomeController>(() => CountryHomeController());
  }
}

