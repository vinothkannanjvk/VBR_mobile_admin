import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/background_scaffold.dart';
import '../../../core/widgets/vbr_logo.dart';
import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      hasDrawer: false,
      body: InkWell(
        onTap: controller.goToWelcome,
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.cyanNeon.withOpacity(0.12),
                          blurRadius: 40,
                          spreadRadius: 10,
                        ),
                        BoxShadow(
                          color: AppColors.goldPrimary.withOpacity(0.15),
                          blurRadius: 60,
                          spreadRadius: 20,
                        ),
                      ],
                    ),
                    child: const VbrLogo(
                      size: 2.2,
                      showSubtitle: true,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Center(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.goldLight,
                      ),
                    );
                  }
                  return Text(
                    'Tap anywhere to start',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.white38,
                      letterSpacing: 1.0,
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

