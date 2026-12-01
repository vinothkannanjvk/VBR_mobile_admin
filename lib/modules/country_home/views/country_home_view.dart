import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_banner_ad_widget.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/background_scaffold.dart';
import '../../../core/widgets/country_flag.dart';
import '../controllers/country_home_controller.dart';

class CountryHomeView extends GetView<CountryHomeController> {
  final CountryType country;
  final String countryName;

  const CountryHomeView({
    super.key,
    this.country = CountryType.malaysia,
    this.countryName = 'Malaysia',
  });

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
            children: [
              // Country Banner Pill
              Container(
                margin: const EdgeInsets.only(top: 6, bottom: 24),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F224D), Color(0xFF081430)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: AppColors.goldBorder,
                    width: 1.6,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.goldPrimary.withOpacity(0.2),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CountryFlagBadge(
                      country: country,
                      size: 26,
                      borderColor: AppColors.goldLight,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      countryName,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),

              // Option Card 1: Magnum, Da Ma Cai, Sports Toto, MPT
              _buildMenuCard(
                iconWidget: _buildLotteryLogos(),
                title: 'Magnum, Da Ma Cai,\nSports Toto, MPT',
                onTap: () => controller.goToMpt('mpt'),
              ),

              const SizedBox(height: 16),

              // Option Card 2: Daily Draw
              _buildMenuCard(
                iconWidget: _buildDragonIcon(),
                title: 'Daily Draw\nGrand Dragon / 9 Lotto',
                onTap: () => controller.goToMpt('daily_draw'),
              ),

              const SizedBox(height: 16),

              // Option Card 3: Sabah 88, Sarawak, Sandakan
              _buildMenuCard(
                iconWidget: _buildEastMalaysiaIcon(),
                title: 'Sabah 88, Sarawak,\nSandakan',
                onTap: () => controller.goToMpt('east_malaysia'),
              ),

              // Unused rectangular space: Banner Ad below menu options
              const SizedBox(height: 12),
              const AppBannerAdWidget(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required Widget iconWidget,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0D1E3F), Color(0xFF08142C)],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.goldBorder.withOpacity(0.8),
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.cyanNeon.withOpacity(0.12),
              blurRadius: 10,
              spreadRadius: 1,
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 48,
              alignment: Alignment.center,
              child: iconWidget,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  height: 1.35,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.goldLight,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLotteryLogos() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 4,
      mainAxisSpacing: 4,
      children: [
        _miniBadge('4', Colors.yellow.shade700, Colors.black),
        _miniBadge('D', Colors.red.shade700, Colors.white),
        _miniBadge('G', Colors.blue.shade700, Colors.white),
        _miniBadge('S', Colors.red.shade900, Colors.white),
      ],
    );
  }

  Widget _miniBadge(String text, Color bgColor, Color textColor) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: Text(
          text,
          style: GoogleFonts.rajdhani(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: textColor,
          ),
        ),
      ),
    );
  }

  Widget _buildDragonIcon() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.goldPrimary.withOpacity(0.15),
        border: Border.all(color: AppColors.goldBorder, width: 1.2),
      ),
      child: const Icon(
        Icons.auto_awesome,
        color: AppColors.goldLight,
        size: 26,
      ),
    );
  }

  Widget _buildEastMalaysiaIcon() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.cyanNeon.withOpacity(0.15),
        border: Border.all(color: AppColors.cyanNeon, width: 1.2),
      ),
      child: const Icon(
        Icons.landscape_rounded,
        color: AppColors.cyanNeon,
        size: 26,
      ),
    );
  }
}

