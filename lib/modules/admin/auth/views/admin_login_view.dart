import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/background_scaffold.dart';
import '../../../auth/widgets/auth_widgets.dart';
import '../controllers/admin_login_controller.dart';

class AdminLoginView extends GetView<AdminLoginController> {
  const AdminLoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 500;
    return BackgroundScaffold(
      hasDrawer: false,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 24,
              vertical: isMobile ? 16 : 24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                padding: EdgeInsets.all(isMobile ? 20 : 28),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0D1E45), Color(0xFF071330)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF1B366B), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.6),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                    BoxShadow(
                      color: AppColors.cyanNeon.withOpacity(0.08),
                      blurRadius: 28,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Form(
                  key: controller.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header with VBR + ADMIN Badge
                      Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0xFFFFF9C4), Color(0xFFFFD54F), Color(0xFFFF9800)],
                              ).createShader(bounds),
                              child: Text(
                                'VBR',
                                style: GoogleFonts.rajdhani(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w900,
                                  fontStyle: FontStyle.italic,
                                  letterSpacing: 2.0,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.goldPrimary,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                'ADMIN',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.black,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Center(child: GoldFlareDivider()),
                      const SizedBox(height: 18),

                      Center(
                        child: Text(
                          'Admin Portal Login',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Center(
                        child: Text(
                          'Enter your credentials to access the management panel',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFF8CA3C7),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Email Field
                      AuthTextField(
                        controller: controller.emailController,
                        hintText: 'Admin Email',
                        prefixIcon: Icons.admin_panel_settings_outlined,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: controller.validateEmail,
                      ),
                      const SizedBox(height: 16),

                      // Password Field
                      Obx(
                        () => AuthTextField(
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
                      ),
                      const SizedBox(height: 14),

                      // Remember Me Checkbox
                      Obx(
                        () => Row(
                          children: [
                            SizedBox(
                              width: 24,
                              height: 24,
                              child: Checkbox(
                                value: controller.rememberMe.value,
                                onChanged: controller.toggleRememberMe,
                                activeColor: AppColors.goldPrimary,
                                checkColor: Colors.black,
                                side: const BorderSide(color: Color(0xFF264C9A), width: 1.5),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Stay signed in on this device',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: const Color(0xFFC7D7F0),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Error message if any
                      Obx(
                        () => controller.errorMessage.value != null
                            ? Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF331414),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: const Color(0xFFFF5252), width: 1),
                                ),
                                child: Text(
                                  controller.errorMessage.value!,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: const Color(0xFFFF8A80),
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),

                      // Submit Button
                      Obx(
                        () => AuthButton(
                          text: 'Sign In to Admin Panel',
                          isLoading: controller.isLoading.value,
                          onPressed: controller.login,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Footer note
                      Center(
                        child: Text(
                          'Authorized Personnel Only • VBR Management Console',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 10.5,
                            color: const Color(0xFF5A729A),
                          ),
                        ),
                      ),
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
