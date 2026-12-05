import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/background_scaffold.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/country_flag.dart';
import 'side_menu_drawer.dart';

class CountryHomeScreen extends StatelessWidget {
  final CountryType country;
  final String countryName;

  const CountryHomeScreen({
    super.key,
    this.country = CountryType.malaysia,
    this.countryName = 'Malaysia',
  });

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      drawer: const SideMenuDrawer(currentRoute: '/country-home'),
      appBar: AppTopBar(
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
                    color: AppTheme.goldBorder,
                    width: 1.6,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.goldPrimary.withOpacity(0.2),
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
                      borderColor: AppTheme.goldLight,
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
                context: context,
                iconWidget: _buildLotteryLogos(),
                title: 'Magnum, Da Ma Cai,\nSports Toto, MPT',
                onTap: () => Navigator.pushNamed(context, '/mpt-screen', arguments: {'segment': 'mpt'}),
              ),

              const SizedBox(height: 16),

              // Option Card 2: Daily Draw (Grand Dragon / 9 Lotto)
              _buildMenuCard(
                context: context,
                iconWidget: _buildDragonIcon(),
                title: 'Daily Draw\nGrand Dragon / 9 Lotto',
                onTap: () => Navigator.pushNamed(context, '/mpt-screen', arguments: {'segment': 'daily_draw'}),
              ),

              const SizedBox(height: 16),

              // Option Card 3: Sabah 88, Sarawak, Sandakan
              _buildMenuCard(
                context: context,
                iconWidget: _buildEastMalaysiaIcon(),
                title: 'Sabah 88, Sarawak,\nSandakan',
                onTap: () => Navigator.pushNamed(context, '/mpt-screen', arguments: {'segment': 'east_malaysia'}),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required BuildContext context,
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
            color: AppTheme.goldBorder.withOpacity(0.8),
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.cyanNeon.withOpacity(0.12),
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
            // Custom Icon / Badge Container
            Container(
              width: 58,
              height: 48,
              alignment: Alignment.center,
              child: iconWidget,
            ),
            const SizedBox(width: 14),
            // Text Title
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
            // Arrow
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

  Widget _buildLotteryLogos() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF081124),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF1E3A70)),
      ),
      child: Wrap(
        spacing: 3,
        runSpacing: 3,
        children: [
          _miniBadge('M', const Color(0xFFD32F2F)),
          _miniBadge('D', const Color(0xFF1976D2)),
          _miniBadge('G', const Color(0xFF388E3C)),
          _miniBadge('S', const Color(0xFFF57C00)),
        ],
      ),
    );
  }

  Widget _miniBadge(String text, Color bg) {
    return Container(
      width: 18,
      height: 18,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildDragonIcon() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFF09142C),
        shape: BoxShape.circle,
        border: Border.all(color: AppTheme.goldLight, width: 1.2),
      ),
      child: const Icon(
        Icons.auto_awesome_rounded,
        color: AppTheme.goldLight,
        size: 24,
      ),
    );
  }

  Widget _buildEastMalaysiaIcon() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFF09142C),
        shape: BoxShape.circle,
        border: Border.all(color: AppTheme.cyanNeon, width: 1.2),
      ),
      child: const Icon(
        Icons.landscape_rounded,
        color: AppTheme.cyanNeon,
        size: 24,
      ),
    );
  }
}

