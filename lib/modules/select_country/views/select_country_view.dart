import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_banner_ad_widget.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/background_scaffold.dart';
import '../../../core/widgets/country_flag.dart';
import '../controllers/select_country_controller.dart';

class SelectCountryView extends GetView<SelectCountryController> {
  const SelectCountryView({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      appBar: const AppTopBar(
        showBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 8),
              // Title: Select Country
              Text(
                'Select Country',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.goldLight,
                  letterSpacing: 0.5,
                  shadows: [
                    Shadow(
                      color: AppColors.goldPrimary.withOpacity(0.5),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Malaysia
              _countryCard(
                country: CountryType.malaysia,
                name: 'Malaysia',
                onTap: controller.onSelectMalaysia,
              ),
              const SizedBox(height: 14),
              // Singapore
              _countryCard(
                country: CountryType.singapore,
                name: 'Singapore',
                onTap: controller.onSelectSingapore,
              ),
              const SizedBox(height: 14),
              // India
              _countryCard(
                country: CountryType.india,
                name: 'India',
                onTap: controller.onSelectIndia,
              ),
              const SizedBox(height: 32),
              // Result Proof Card
              InkWell(
                onTap: controller.onSelectResultProof,
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0F224D), Color(0xFF081430)],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: AppColors.goldBorder,
                      width: 1.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.cyanNeon.withOpacity(0.18),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                      BoxShadow(
                        color: AppColors.goldPrimary.withOpacity(0.2),
                        blurRadius: 20,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.goldPrimary.withOpacity(0.25),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: const Icon(
                          Icons.emoji_events_rounded,
                          size: 58,
                          color: AppColors.goldLight,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Result\nProof',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.goldLight,
                          height: 1.2,
                          shadows: [
                            Shadow(
                              color: AppColors.goldPrimary.withOpacity(0.5),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Unused rectangular space: Banner Ad below Result Proof Card
              const SizedBox(height: 12),
              const AppBannerAdWidget(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _countryCard({
    required CountryType country,
    required String name,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F1E3D), Color(0xFF091326)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.goldBorder.withOpacity(0.8),
                width: 1.4,
              ),
            ),
            child: Row(
              children: [
                CountryFlagBadge(
                  country: country,
                  size: 34,
                  borderColor: AppColors.goldLight,
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Text(
                    name,
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.goldLight,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

