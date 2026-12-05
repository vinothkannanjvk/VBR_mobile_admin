import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/services/ad_service.dart';
import '../core/services/session_service.dart';
import '../theme/app_theme.dart';
import '../widgets/background_scaffold.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/country_flag.dart';
import 'side_menu_drawer.dart';

class SelectCountryScreen extends StatelessWidget {
  const SelectCountryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      drawer: const SideMenuDrawer(currentRoute: '/select-country'),
      appBar: AppTopBar(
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
                  color: AppTheme.goldLight,
                  letterSpacing: 0.5,
                  shadows: [
                    Shadow(
                      color: AppTheme.goldPrimary.withOpacity(0.5),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Country 1: Malaysia
              _countryCard(
                context: context,
                country: CountryType.malaysia,
                name: 'Malaysia',
                onTap: () => _navigateWithAd(context, '/country-home', 'malaysia'),
              ),

              const SizedBox(height: 14),

              // Country 2: Singapore
              _countryCard(
                context: context,
                country: CountryType.singapore,
                name: 'Singapore',
                onTap: () => _navigateWithAd(context, '/pool-screen', 'singapore'),
              ),

              const SizedBox(height: 14),

              // Country 3: India
              _countryCard(
                context: context,
                country: CountryType.india,
                name: 'India',
                onTap: () => _navigateWithAd(context, '/india-home', 'india'),
              ),

              const SizedBox(height: 32),

              // Result Proof Card with Golden Trophy
              InkWell(
                onTap: () => _navigateWithAd(context, '/result-proof', null),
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
                      color: AppTheme.goldBorder,
                      width: 1.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.cyanNeon.withOpacity(0.18),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                      BoxShadow(
                        color: AppTheme.goldPrimary.withOpacity(0.2),
                        blurRadius: 20,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Golden Trophy
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppTheme.goldPrimary.withOpacity(0.25),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: const Icon(
                          Icons.emoji_events_rounded,
                          size: 58,
                          color: AppTheme.goldLight,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Result\nProof',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.goldLight,
                          height: 1.2,
                          shadows: [
                            Shadow(
                              color: AppTheme.goldPrimary.withOpacity(0.5),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _countryCard({
    required BuildContext context,
    required CountryType country,
    required String name,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF0E1F42), Color(0xFF091428)],
          ),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: AppTheme.goldBorder,
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            CountryFlagBadge(
              country: country,
              size: 34,
              borderColor: AppTheme.goldLight,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                name,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: AppTheme.goldLight,
            ),
          ],
        ),
      ),
    );
  }

  void _navigateWithAd(BuildContext context, String route, String? countryKey) {
    if (countryKey != null && Get.isRegistered<SessionService>()) {
      Get.find<SessionService>().updateSelectedCountry(countryKey);
    }
    if (Get.isRegistered<IAdService>()) {
      Get.find<IAdService>().showInterstitialAd(
        onComplete: () => Navigator.pushNamed(context, route),
      );
    } else {
      Navigator.pushNamed(context, route);
    }
  }
}

