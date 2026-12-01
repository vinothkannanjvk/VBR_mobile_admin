import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_loading_overlay.dart';
import '../../../core/widgets/background_scaffold.dart';
import '../controllers/login_controller.dart';
import '../widgets/auth_widgets.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      hasDrawer: false,
      body: Obx(
        () => AppLoadingOverlay(
          isLoading: controller.isLoading.value,
          message: 'Signing in...',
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
                        title: 'Login',
                        subtitle: 'Welcome back! Please login with your registered email',
                      ),
                      const SizedBox(height: 24),

                      // Registered Email Address Input
                      AuthTextField(
                        controller: controller.emailController,
                        hintText: 'Email Address',
                        prefixIcon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: controller.validateEmail,
                      ),
                      const SizedBox(height: 14),

                      // Password Input
                      AuthTextField(
                        controller: controller.passwordController,
                        hintText: 'Password',
                        prefixIcon: Icons.lock_outline_rounded,
                        isPassword: true,
                        isPasswordVisible: controller.isPasswordVisible.value,
                        onTogglePassword: controller.togglePasswordVisibility,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => controller.login(),
                        validator: controller.validatePassword,
                      ),

                      // Error banner on invalid credentials or network failure
                      if (controller.errorMessage.value != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF381015).withOpacity(0.85),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFFF5252).withOpacity(0.55),
                              ),
                            ),
                            child: Text(
                              controller.errorMessage.value!,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: const Color(0xFFFF8A80),
                              ),
                            ),
                          ),
                        ),

                      // Forgot Password Link (right-aligned)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 10, bottom: 22),
                          child: GestureDetector(
                            onTap: controller.goToForgotPassword,
                            child: Text(
                              'Forgot Password?',
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.goldLight,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Login CTA Button
                      AuthButton(
                        text: 'Login',
                        isLoading: controller.isLoading.value,
                        onPressed: controller.login,
                      ),
                      const SizedBox(height: 32),

                      // Footer: Don't have an account? Sign Up
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 32,
                              height: 1,
                              color: const Color(0xFF2A4365),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              "Don't have an account? ",
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                color: const Color(0xFFC7D7F0),
                              ),
                            ),
                            GestureDetector(
                              onTap: controller.goToSignup,
                              child: Text(
                                'Sign Up',
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.goldLight,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              width: 32,
                              height: 1,
                              color: const Color(0xFF2A4365),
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
