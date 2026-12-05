import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_constants.dart';
import '../core/services/ad_service.dart';
import '../theme/app_theme.dart';
import '../widgets/background_scaffold.dart';
import '../widgets/app_top_bar.dart';
import 'side_menu_drawer.dart';

class KeralaGuessingScreen extends StatelessWidget {
  const KeralaGuessingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      drawer: const SideMenuDrawer(currentRoute: '/kerala-guessing'),
      appBar: AppTopBar(
        showBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            children: [
              // Banner Badge with Laurel Leaves / Border: Kerala Dear Lottery Guessing
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 4, bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF102450), Color(0xFF081430)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AppTheme.goldBorder,
                    width: 1.6,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.goldPrimary.withOpacity(0.2),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.stars_rounded, color: AppTheme.goldLight, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        'Kerala Dear Lottery\nGuessing',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.goldLight,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.stars_rounded, color: AppTheme.goldLight, size: 22),
                    ],
                  ),
                ),
              ),

              // Date Pill
              _buildDatePill(AppConstants.currentDateStr),

              const SizedBox(height: 16),

              // Section 1: ABC
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0E1E42), Color(0xFF08132A)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppTheme.cardBorderBlue,
                    width: 1.4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Pill: ABC
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: AppTheme.goldGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'ABC',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Numbers: 192, 087, 614, 835
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '192, 087, 614, 835',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.rajdhani(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2.0,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Section 2: 4D
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0E1E42), Color(0xFF08132A)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppTheme.cardBorderBlue,
                    width: 1.4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Pill: 4D
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: AppTheme.goldGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '4D',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Numbers: 5192, 9087, 3614, 8835
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '5192, 9087, 3614, 8835',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.rajdhani(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.6,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // VIP Number Watch Pill Button
              InkWell(
                onTap: () {
                  final adService = Get.isRegistered<IAdService>()
                      ? Get.find<IAdService>()
                      : (Get.isRegistered<AdService>() ? Get.find<AdService>() : null);
                  if (adService != null) {
                    adService.showInterstitialAd(
                      onComplete: () {
                        Navigator.pushNamed(context, '/vip-watch', arguments: {'country': 'india'});
                        adService.loadInterstitialAd();
                      },
                    );
                  } else {
                    Navigator.pushNamed(context, '/vip-watch', arguments: {'country': 'india'});
                  }
                },
                borderRadius: BorderRadius.circular(30),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F224D), Color(0xFF091632)],
                    ),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: AppTheme.goldBorder,
                      width: 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.goldPrimary.withOpacity(0.2),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.workspace_premium_rounded,
                        color: AppTheme.goldLight,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'VIP Number Watch  >',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.goldLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDatePill(String dateStr) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF09142C),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1E3A70)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.calendar_month_rounded,
            size: 15,
            color: AppTheme.goldLight,
          ),
          const SizedBox(width: 8),
          Text(
            dateStr,
            style: GoogleFonts.rajdhani(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: AppTheme.goldLight,
            ),
          ),
        ],
      ),
    );
  }
}
