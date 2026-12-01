import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_banner_ad_widget.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/background_scaffold.dart';
import '../../../core/widgets/vbr_logo.dart';
import '../controllers/about_us_controller.dart';

class AboutUsView extends GetView<AboutUsController> {
  const AboutUsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      appBar: const AppTopBar(
        title: 'About Us',
        showBackButton: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.goldLight,
          backgroundColor: const Color(0xFF071430),
          onRefresh: controller.refreshContent,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.goldPrimary.withOpacity(0.18),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const VbrLogo(size: 2.0, showSubtitle: false),
                ),
                const SizedBox(height: 12),
                Text(
                  'VBR Prediction Analyst',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.goldLight,
                    shadows: [
                      Shadow(
                        color: AppColors.goldPrimary.withOpacity(0.5),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Dynamic Description Container
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0E1F42), Color(0xFF08142A)],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFF1E3A70), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Obx(() {
                    if (controller.isLoading.value && controller.aboutText.value.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.goldLight,
                          ),
                        ),
                      );
                    }

                    if (controller.errorMessage.value != null && controller.aboutText.value.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Column(
                          children: [
                            Text(
                              controller.errorMessage.value!,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: const Color(0xFFE57373),
                              ),
                            ),
                            const SizedBox(height: 12),
                            InkWell(
                              onTap: controller.loadAboutUs,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF13274F),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.goldBorder, width: 1),
                                ),
                                child: Text(
                                  'Retry',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.goldLight,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final displayText = controller.aboutText.value.isEmpty
                        ? 'No description available at the moment.'
                        : controller.aboutText.value;

                    return Text(
                      displayText,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: const Color(0xFFC7D7F0),
                        height: 1.6,
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF081226),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.goldBorder, width: 1.2),
                  ),
                  child: Text(
                    'Version: 1.0.0',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.goldLight,
                    ),
                  ),
                ),

                // Unused rectangular space: Banner Ad
                const SizedBox(height: 16),
                const AppBannerAdWidget(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
