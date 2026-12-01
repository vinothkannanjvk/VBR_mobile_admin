import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_loading_overlay.dart';
import '../../../core/widgets/background_scaffold.dart';
import '../../../data/models/auth_model.dart';
import '../controllers/signup_controller.dart';
import '../widgets/auth_widgets.dart';

class SignupView extends GetView<SignupController> {
  const SignupView({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      hasDrawer: false,
      body: Obx(
        () => AppLoadingOverlay(
          isLoading: controller.isLoading.value,
          message: 'Creating account...',
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Form(
                  key: controller.formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AuthHeader(
                        title: 'Sign Up',
                        subtitle: 'Create a new account to get started',
                      ),
                      const SizedBox(height: 20),

                      // 1. Full Name
                      AuthTextField(
                        controller: controller.fullNameController,
                        hintText: 'Full Name',
                        prefixIcon: Icons.person_outline_rounded,
                        textInputAction: TextInputAction.next,
                        validator: controller.validateFullName,
                      ),
                      const SizedBox(height: 12),

                      // 2. Email Address
                      AuthTextField(
                        controller: controller.emailController,
                        hintText: 'Email Address',
                        prefixIcon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: controller.validateEmail,
                      ),
                      const SizedBox(height: 12),

                      // 3. Mobile Number with Country Code Selector (Malaysia +60, Singapore +65, India +91 ONLY)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PopupMenuButton<CountryDialCode>(
                            key: const Key('signup_country_code_dropdown'),
                            color: const Color(0xFF0C1935),
                            initialValue: controller.selectedCountryCode.value,
                            onSelected: controller.setCountryCode,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(color: Color(0xFF1B3566)),
                            ),
                            itemBuilder: (context) {
                              return controller.availableCountries.map((country) {
                                return PopupMenuItem<CountryDialCode>(
                                  value: country,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(country.flag, style: const TextStyle(fontSize: 16)),
                                      const SizedBox(width: 8),
                                      Text(
                                        '${country.name} (${country.dialCode})',
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList();
                            },
                            child: Container(
                              height: 52,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF071433),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: const Color(0xFF1B3566),
                                  width: 1.2,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    controller.selectedCountryCode.value.flag,
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    controller.selectedCountryCode.value.dialCode,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: AppColors.goldLight,
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AuthTextField(
                              controller: controller.phoneController,
                              hintText: 'Mobile Number',
                              prefixIcon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              validator: controller.validatePhone,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // 4. Password
                      AuthTextField(
                        controller: controller.passwordController,
                        hintText: 'Password',
                        prefixIcon: Icons.lock_outline_rounded,
                        isPassword: true,
                        isPasswordVisible: controller.isPasswordVisible.value,
                        onTogglePassword: controller.togglePasswordVisibility,
                        textInputAction: TextInputAction.next,
                        validator: controller.validatePassword,
                      ),
                      const SizedBox(height: 12),

                      // 5. Confirm Password
                      AuthTextField(
                        controller: controller.confirmPasswordController,
                        hintText: 'Confirm Password',
                        prefixIcon: Icons.lock_outline_rounded,
                        isPassword: true,
                        isPasswordVisible: controller.isConfirmPasswordVisible.value,
                        onTogglePassword: controller.toggleConfirmPasswordVisibility,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => controller.signup(),
                        validator: controller.validateConfirmPassword,
                      ),
                      const SizedBox(height: 12),

                      // Terms and Privacy Checkbox Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 28,
                            height: 28,
                            child: Checkbox(
                              value: controller.agreeToTerms.value,
                              onChanged: controller.toggleTerms,
                              activeColor: AppColors.goldPrimary,
                              checkColor: Colors.black,
                              side: const BorderSide(
                                color: Color(0xFF1B3566),
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: GoogleFonts.poppins(
                                  fontSize: 11.5,
                                  color: const Color(0xFF8CA3C7),
                                  height: 1.35,
                                ),
                                children: [
                                  const TextSpan(text: 'I agree to the '),
                                  TextSpan(
                                    text: 'Terms and Conditions',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.goldLight,
                                      decoration: TextDecoration.underline,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = controller.openTerms,
                                  ),
                                  const TextSpan(text: ' and '),
                                  TextSpan(
                                    text: 'Privacy Policy',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.goldLight,
                                      decoration: TextDecoration.underline,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = controller.openPrivacy,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Consent or API error message
                      if (controller.errorMessage.value != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, bottom: 4),
                          child: Text(
                            controller.errorMessage.value!,
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              color: const Color(0xFFFF8A80),
                            ),
                          ),
                        ),
                      const SizedBox(height: 18),

                      // Sign Up CTA Button
                      AuthButton(
                        text: 'Sign Up',
                        isLoading: controller.isLoading.value,
                        onPressed: controller.signup,
                      ),
                      const SizedBox(height: 24),

                      // Footer: Already have an account? Login
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already have an account? ',
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                color: const Color(0xFFC7D7F0),
                              ),
                            ),
                            GestureDetector(
                              onTap: controller.goToLogin,
                              child: Text(
                                'Login',
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.goldLight,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
