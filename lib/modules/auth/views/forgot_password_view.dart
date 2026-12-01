import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_loading_overlay.dart';
import '../../../core/widgets/background_scaffold.dart';
import '../controllers/forgot_password_controller.dart';
import '../widgets/auth_widgets.dart';

class ForgotPasswordView extends GetView<ForgotPasswordController> {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      hasDrawer: false,
      body: Obx(
        () => AppLoadingOverlay(
          isLoading: controller.isLoading.value,
          message: 'Sending reset link...',
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: controller.isSuccess.value
                    ? _buildSuccessCard(context)
                    : _buildForm(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    return Form(
      key: controller.formKey,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthHeader(
            title: 'Forgot Password',
            subtitle:
                'Enter your registered email or mobile number\nto reset your password',
          ),
          const SizedBox(height: 28),

          // Email or Mobile Number Input
          AuthTextField(
            controller: controller.identifierController,
            hintText: 'Email or Mobile Number',
            prefixIcon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => controller.sendResetLink(),
            validator: controller.validateIdentifier,
          ),
          const SizedBox(height: 24),

          // Send Reset Link CTA Button
          Obx(
            () => AuthButton(
              text: 'Send Reset Link',
              isLoading: controller.isLoading.value,
              onPressed: controller.sendResetLink,
            ),
          ),
          const SizedBox(height: 32),

          // Footer: Remember your password? Login
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Remember your password? ',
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
    );
  }

  Widget _buildSuccessCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F224D), Color(0xFF081430)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.cardBorderBlue, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: AppColors.cyanNeon.withOpacity(0.15),
            blurRadius: 20,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF081228),
              border: Border.all(color: AppColors.cyanNeon, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.cyanNeon.withOpacity(0.35),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(
              Icons.mark_email_read_outlined,
              size: 38,
              color: AppColors.cyanNeon,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Reset Link Sent!',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'A password reset link has been sent to:\n${controller.identifierController.text.trim()}\n\nPlease check your inbox to reset your password.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF8CA3C7),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 26),
          AuthButton(
            text: 'Back to Login',
            onPressed: controller.goToLogin,
          ),
        ],
      ),
    );
  }
}
