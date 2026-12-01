import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/session_service.dart';
import '../../../data/repositories/app_repository.dart';
import '../../logout/views/logout_view.dart';

class SideMenuController extends GetxController {
  final AppRepository repository;

  SideMenuController({required this.repository}) {
    userProfile = repository.getUserProfile();
  }

  late Map<String, dynamic> userProfile;

  Map<String, dynamic> get currentProfile {
    if (Get.isRegistered<SessionService>()) {
      final user = Get.find<SessionService>().currentUser.value;
      if (user != null) {
        return {
          'id': user.id,
          'name': user.name,
          'phone': user.phone,
          'email': user.email,
          'isVip': user.isVip,
          'isEmailVerified': user.isEmailVerified,
        };
      }
    }
    return repository.getUserProfile();
  }

  @override
  void onInit() {
    super.onInit();
    userProfile = currentProfile;
  }

  void navigateTo(String route) {
    if (Get.context != null && (Scaffold.maybeOf(Get.context!)?.isDrawerOpen ?? false)) {
      Navigator.of(Get.context!).pop();
    }
    if (Get.currentRoute != route) {
      Get.toNamed(route);
    }
  }

  void openLogout() {
    if (Get.context != null && (Scaffold.maybeOf(Get.context!)?.isDrawerOpen ?? false)) {
      Navigator.of(Get.context!).pop();
    }
    Get.dialog(
      const LogoutConfirmationDialog(),
      barrierDismissible: true,
    );
  }
}
