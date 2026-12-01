import 'dart:async';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/session_service.dart';

class SplashController extends GetxController {
  final SessionService sessionService;

  SplashController({SessionService? sessionService})
      : sessionService = sessionService ??
            (Get.isRegistered<SessionService>()
                ? Get.find<SessionService>()
                : Get.put(SessionService()));

  Timer? _timer;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer(const Duration(milliseconds: 3000), () {
      navigateNext();
    });
  }

  Future<void> navigateNext() async {
    if (isLoading.value) return;
    _timer?.cancel();
    isLoading.value = true;
    try {
      if (!sessionService.isLoggedIn.value) {
        await sessionService.restoreSession();
      }

      if (sessionService.isLoggedIn.value) {
        if (Get.isRegistered<AuthService>() &&
            sessionService.refreshToken.value != null &&
            sessionService.refreshToken.value!.isNotEmpty) {
          final authService = Get.find<AuthService>();
          final refreshRes = await authService.refreshToken();
          if (!refreshRes.success && !sessionService.isLoggedIn.value) {
            // Token expired and cannot be restored, redirect to login
            Get.offAllNamed(AppRoutes.login);
            return;
          }
        }

        final savedRoute = sessionService.savedCountryRoute;
        if (savedRoute != null) {
          Get.offAllNamed(savedRoute);
        } else {
          Get.offAllNamed(AppRoutes.selectCountry);
        }
      } else {
        Get.offNamed(AppRoutes.welcome);
      }
    } finally {
      isLoading.value = false;
    }
  }

  void goToWelcome() {
    navigateNext();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
