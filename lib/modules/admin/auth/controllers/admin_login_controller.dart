import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/routes/admin_routes.dart';
import '../../../../core/services/admin_session_service.dart';
import '../../../../data/repositories/admin_repository.dart';

class AdminLoginController extends GetxController {
  final IAdminRepository repository;
  final AdminSessionService sessionService;

  AdminLoginController({
    required this.repository,
    required this.sessionService,
  });

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController(text: 'admin@vbr.com');
  // Keep password empty by default in production release builds; prefill only in non-release/dev runs.
  final passwordController = TextEditingController(
    text: kReleaseMode ? '' : 'Admin@123456789',
  );

  final RxBool isPasswordVisible = false.obs;
  final RxBool isLoading = false.obs;
  final RxBool rememberMe = true.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleRememberMe(bool? val) {
    if (val != null) rememberMe.value = val;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter admin email';
    }
    if (!GetUtils.isEmail(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter admin password';
    }
    if (value.length < 5) {
      return 'Password must be at least 5 characters';
    }
    return null;
  }

  Future<void> login() async {
    errorMessage.value = null;
    if (!formKey.currentState!.validate()) {
      return;
    }

    isLoading.value = true;
    try {
      final success = await repository.loginAdmin(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      if (success) {
        if (!sessionService.isAdminLoggedIn.value) {
          sessionService.saveAdminSession(
            name: 'Admin',
            email: emailController.text.trim(),
            role: 'Super Admin',
          );
        }
        Get.offAllNamed(AdminRoutes.panel);
      } else {
        errorMessage.value = 'Invalid administrator credentials';
      }
    } catch (e) {
      errorMessage.value = 'An unexpected error occurred. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }
}
