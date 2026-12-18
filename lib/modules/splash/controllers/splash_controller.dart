import 'dart:async';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/push_notification_service.dart';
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
    if (!sessionService.isLoggedIn.value) {
      sessionService.restoreSession();
    }
    _timer = Timer(const Duration(milliseconds: 1200), () {
      navigateNext();
    });
  }

  Future<void> _refreshTokenInBackground() async {
    if (!Get.isRegistered<AuthService>()) return;
    final token = sessionService.refreshToken.value;
    if (token == null || token.isEmpty) return;
    try {
      final refreshRes = await Get.find<AuthService>().refreshToken();
      if (refreshRes.isUnauthorized && !sessionService.isLoggedIn.value) {
        Get.offAllNamed(AppRoutes.welcome);
      }
    } catch (_) {}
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
        Get.offAllNamed(AppRoutes.selectCountry);
        unawaited(_refreshTokenInBackground());
      } else {
        Get.offNamed(AppRoutes.welcome);
      }

      if (Get.isRegistered<PushNotificationService>() &&
          Get.find<PushNotificationService>()
              .consumePendingNotificationsNavigation()) {
        Get.toNamed(AppRoutes.notifications);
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
