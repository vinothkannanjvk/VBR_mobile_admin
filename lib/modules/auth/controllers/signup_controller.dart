import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/auth_service.dart';
import '../../../data/models/auth_model.dart';

class SignupController extends GetxController {
  final AuthService authService;

  SignupController({
    required this.authService,
  });

  final formKey = GlobalKey<FormState>();
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final Rx<CountryDialCode> selectedCountryCode = CountryDialCode.malaysia.obs;
  final RxBool isPasswordVisible = false.obs;
  final RxBool isConfirmPasswordVisible = false.obs;
  final RxBool agreeToTerms = false.obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  List<CountryDialCode> get availableCountries => CountryDialCode.supported;

  void setCountryCode(CountryDialCode country) {
    selectedCountryCode.value = country;
    if (phoneController.text.trim().isNotEmpty) {
      formKey.currentState?.validate();
    }
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  void toggleTerms(bool? value) {
    agreeToTerms.value = value ?? false;
  }

  String? validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your full name';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email address';
    }
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String _normalizeLocalDigits(String raw, CountryDialCode country) {
    var digits = raw.trim().replaceAll(RegExp(r'[\s\-\(\)]'), '');
    // Strip matching country dial code if pasted with prefix
    final bareCode = country.dialCode.replaceFirst('+', '');
    if (digits.startsWith(country.dialCode)) {
      digits = digits.substring(country.dialCode.length);
    } else if (digits.startsWith(bareCode) && digits.length > bareCode.length + 6) {
      digits = digits.substring(bareCode.length);
    }
    if (country.code == 'MY' && digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    return digits;
  }

  String? validatePhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your mobile number';
    }

    final country = selectedCountryCode.value;
    final rawNoSeparators = trimmed.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (rawNoSeparators.startsWith('+') && !rawNoSeparators.startsWith(country.dialCode)) {
      return 'Number prefix must match selected country (${country.dialCode})';
    }

    final digits = _normalizeLocalDigits(trimmed, country);
    if (!RegExp(r'^\d+$').hasMatch(digits)) {
      return 'Please enter digits only for mobile number';
    }

    switch (country.code) {
      case 'MY':
        if (!RegExp(r'^1\d{8,9}$').hasMatch(digits)) {
          return 'Enter a valid Malaysia mobile number (9-10 digits starting with 1)';
        }
        break;
      case 'SG':
        if (!RegExp(r'^[89]\d{7}$').hasMatch(digits)) {
          return 'Enter a valid Singapore mobile number (8 digits starting with 8 or 9)';
        }
        break;
      case 'IN':
        if (!RegExp(r'^[6-9]\d{9}$').hasMatch(digits)) {
          return 'Enter a valid India mobile number (10 digits starting with 6-9)';
        }
        break;
    }

    return null;
  }

  String get formattedPhoneWithCountryCode {
    final country = selectedCountryCode.value;
    final digits = _normalizeLocalDigits(phoneController.text, country);
    return '${country.dialCode} $digits';
  }

  String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please confirm your password';
    }
    if (value != passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  Future<void> signup() async {
    if (isLoading.value) return;
    errorMessage.value = null;
    if (formKey.currentState != null && !formKey.currentState!.validate()) {
      return;
    }

    if (!agreeToTerms.value) {
      errorMessage.value = 'Please agree to the Terms and Conditions and Privacy Policy';
      return;
    }

    isLoading.value = true;
    try {
      final country = selectedCountryCode.value;
      final fullPhone = formattedPhoneWithCountryCode;

      final response = await authService.register(
        fullName: fullNameController.text.trim(),
        email: emailController.text.trim().toLowerCase(),
        phone: fullPhone,
        countryCode: country.dialCode,
        password: passwordController.text,
      );

      if (response.success) {
        if (!Get.testMode) {
          Get.snackbar(
            'Success',
            response.message.isNotEmpty
                ? response.message
                : 'Account registered successfully! Please login.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF2E7D32).withOpacity(0.9),
            colorText: Colors.white,
            margin: const EdgeInsets.all(16),
            borderRadius: 12,
          );
        }
        Get.offNamed(AppRoutes.login);
      } else {
        errorMessage.value = response.message;
        if (!Get.testMode) {
          Get.snackbar(
            'Registration Failed',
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
          'Registration Error',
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

  void goToLogin() {
    if (isLoading.value) return;
    Get.toNamed(AppRoutes.login);
  }

  void openTerms() {
    if (isLoading.value) return;
    Get.toNamed(AppRoutes.terms);
  }

  void openPrivacy() {
    if (isLoading.value) return;
    Get.toNamed(AppRoutes.privacy);
  }

  @override
  void onClose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
