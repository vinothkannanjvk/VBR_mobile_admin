import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/background_scaffold.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/vbr_logo.dart';
import 'side_menu_drawer.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      drawer: const SideMenuDrawer(currentRoute: '/about-us'),
      appBar: AppTopBar(
        title: 'About Us',
        showBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),

              // Center Golden VBR Logo
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.goldPrimary.withOpacity(0.18),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const VbrLogo(size: 2.0, showSubtitle: false),
              ),

              const SizedBox(height: 12),

              // Title: VBR Prediction Analyst
              Text(
                'VBR Prediction Analyst',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.goldLight,
                  shadows: [
                    Shadow(
                      color: AppTheme.goldPrimary.withOpacity(0.5),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Description Card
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
                child: Text(
                  'VBR provides daily 3D & 4D number prediction and analysis for Malaysia, Singapore & India (Kerala).',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFFC7D7F0),
                    height: 1.6,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Version Badge: Version: 1.0.0
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF081226),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.goldBorder, width: 1.2),
                ),
                child: Text(
                  'Version: 1.0.0',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.goldLight,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

