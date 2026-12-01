import 'package:get/get.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/session_service.dart';
import '../controllers/forgot_password_controller.dart';
import '../controllers/login_controller.dart';
import '../controllers/signup_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginController>(
      () => LoginController(
        authService: Get.find<AuthService>(),
        sessionService: Get.find<SessionService>(),
      ),
      fenix: true,
    );
    Get.lazyPut<SignupController>(
      () => SignupController(
        authService: Get.find<AuthService>(),
      ),
      fenix: true,
    );
    Get.lazyPut<ForgotPasswordController>(
      () => ForgotPasswordController(
        authService: Get.find<AuthService>(),
      ),
      fenix: true,
    );
  }
}

