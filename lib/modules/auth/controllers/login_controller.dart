import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/session_service.dart';

class LoginController extends GetxController {
  final AuthService authService;
  final SessionService sessionService;

  LoginController({
    required this.authService,
    required this.sessionService,
  });

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final RxBool isPasswordVisible = false.obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email address';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  Future<void> login() async {
    if (isLoading.value) return;
    errorMessage.value = null;
    if (formKey.currentState != null && !formKey.currentState!.validate()) {
      return;
    }

    isLoading.value = true;
    try {
      final response = await authService.login(
        email: emailController.text.trim().toLowerCase(),
        password: passwordController.text,
      );

      if (response.success) {
        passwordController.clear();
        // Navigate to saved country if already selected, otherwise select country
        final savedRoute = sessionService.savedCountryRoute;
        if (savedRoute != null) {
          Get.offAllNamed(savedRoute);
        } else {
          Get.offAllNamed(AppRoutes.selectCountry);
        }
      } else {
        errorMessage.value = response.message;
        if (!Get.testMode) {
          Get.snackbar(
            'Login Failed',
            response.message,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFFE53935).withOpacity(0.85),
            colorText: Colors.white,
            margin: const EdgeInsets.all(16),
            borderRadius: 12,
          );
        }
      }
    } catch (e) {
      errorMessage.value = 'An unexpected error occurred. Please try again.';
      if (!Get.testMode) {
        Get.snackbar(
          'Login Error',
          errorMessage.value!,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFE53935).withOpacity(0.85),
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  void goToSignup() {
    if (isLoading.value) return;
    Get.toNamed(AppRoutes.signup);
  }

  void goToForgotPassword() {
    if (isLoading.value) return;
    Get.toNamed(AppRoutes.forgotPassword);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
