import 'package:get/get.dart';
import '../../../../core/services/admin_session_service.dart';
import '../../../../data/repositories/admin_repository.dart';
import '../controllers/admin_login_controller.dart';

class AdminLoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminLoginController>(
      () => AdminLoginController(
        repository: Get.find<IAdminRepository>(),
        sessionService: Get.find<AdminSessionService>(),
      ),
    );
  }
}
