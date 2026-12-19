import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/background_scaffold.dart';
import '../../../core/widgets/country_flag.dart';
import '../../../shared/widgets/vbr_button.dart';
import '../controllers/welcome_controller.dart';

class WelcomeView extends GetView<WelcomeController> {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      hasDrawer: false,
      appBar: AppTopBar(
        showBackButton: true,
        showMenuButton: false,
        onBack: controller.goBack,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 10.0),
          child: Column(
            children: [
              const SizedBox(height: 10),
              // Main Golden Bordered Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF0F1D3D), Color(0xFF0A1329)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.goldBorder,
                    width: 1.6,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.goldPrimary.withOpacity(0.18),
                      blurRadius: 16,
                      spreadRadius: 2,
                    ),
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 10,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Heading
                    Text(
                      'Welcome to my\nfamily members',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.goldText,
                        height: 1.3,
                        shadows: [
                          Shadow(
                            color: AppColors.goldPrimary.withOpacity(0.4),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Description
                    Text(
                      'This APP provides prediction for\nMalaysia, Singapore & India\n3D & 4D number analysts.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFFC7D7F0),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 22),
                    // 3 Circular Flags
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _flagItem(CountryType.malaysia, 'Malaysia'),
                          const SizedBox(width: 24),
                          _flagItem(CountryType.singapore, 'Singapore'),
                          const SizedBox(width: 24),
                          _flagItem(CountryType.india, 'India'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Big 3D & 4D Text Banner
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [Color(0xFF00E5FF), Color(0xFF1E88E5)],
                            ).createShader(bounds),
                            child: Text(
                              '3D ',
                              style: GoogleFonts.rajdhani(
                                fontSize: 42,
                                fontWeight: FontWeight.w900,
                                fontStyle: FontStyle.italic,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    color: AppColors.cyanNeon.withOpacity(0.6),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Text(
                            '& ',
                            style: GoogleFonts.rajdhani(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white70,
                            ),
                          ),
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [Color(0xFFFFDF00), Color(0xFFFFA000)],
                            ).createShader(bounds),
                            child: Text(
                              '4D',
                              style: GoogleFonts.rajdhani(
                                fontSize: 42,
                                fontWeight: FontWeight.w900,
                                fontStyle: FontStyle.italic,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    color: AppColors.goldPrimary.withOpacity(0.6),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    // Thank you text
                    Text(
                      'Thank you!\nVBR Prediction Analyst',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 24),
                    // LET'S GO! Button
                    VbrButton(
                      text: "LET'S GO! >>",
                      onPressed: controller.onLetsGoPressed,
                    ),
                    const SizedBox(height: 16),
                    // Terms & Conditions link
                    GestureDetector(
                      onTap: () => Get.toNamed(AppRoutes.terms),
                      child: Text(
                        'Terms & Conditions Apply',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: Colors.white54,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _flagItem(CountryType country, String label) {
    return Column(
      children: [
        CountryFlagBadge(
          country: country,
          size: 44,
          borderColor: AppColors.goldLight,
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: Colors.white70,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

