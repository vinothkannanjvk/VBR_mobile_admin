import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/session_service.dart';

class CountryHomeController extends GetxController {
  void goToMpt([String segment = 'mpt']) {
    if (Get.isRegistered<SessionService>()) {
      Get.find<SessionService>().updateSelectedSegment(segment);
    }
    Get.toNamed(AppRoutes.mpt, arguments: {'segment': segment});
  }
}

