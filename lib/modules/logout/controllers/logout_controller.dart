import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/session_service.dart';

class LogoutController extends GetxController {
  final RxBool isLoading = false.obs;

  Future<void> confirmLogout() async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      if (Get.isRegistered<AuthService>()) {
        await Get.find<AuthService>().logout();
      } else if (Get.isRegistered<SessionService>()) {
        await Get.find<SessionService>().clearSession();
      }
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
      Get.offAllNamed(AppRoutes.welcome);
    } finally {
      isLoading.value = false;
    }
  }

  void cancelLogout() {
    if (isLoading.value) return;
    Get.back();
  }
}

