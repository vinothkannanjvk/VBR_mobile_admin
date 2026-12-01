import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/auth_service.dart';

class ForgotPasswordController extends GetxController {
  final AuthService authService;

  ForgotPasswordController({
    required this.authService,
  });

  final formKey = GlobalKey<FormState>();
  final identifierController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool isSuccess = false.obs;
  final RxnString errorMessage = RxnString();

  String? validateIdentifier(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email or mobile number';
    }
    if (trimmed.contains('@')) {
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(trimmed)) {
        return 'Please enter a valid email address';
      }
    } else {
      final cleanDigits = trimmed.replaceAll(RegExp(r'[\s\-\+\(\)]'), '');
      if (cleanDigits.length < 7) {
        return 'Please enter a valid mobile number';
      }
    }
    return null;
  }

  Future<void> sendResetLink() async {
    if (isLoading.value) return;
    errorMessage.value = null;
    if (formKey.currentState != null && !formKey.currentState!.validate()) {
      return;
    }

    isLoading.value = true;
    try {
      final response = await authService.forgotPassword(
        identifier: identifierController.text.trim(),
      );

      if (response.success) {
        isSuccess.value = true;
      } else {
        errorMessage.value = response.message;
        if (!Get.testMode) {
          Get.snackbar(
            'Error',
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
    } finally {
      isLoading.value = false;
    }
  }

  void goToLogin() {
    if (isLoading.value) return;
    Get.offNamed(AppRoutes.login);
  }

  @override
  void onClose() {
    identifierController.dispose();
    super.onClose();
  }
}

