import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../modules/welcome/widgets/disclaimer_dialog.dart';
import '../theme/app_theme.dart';
import '../widgets/background_scaffold.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/country_flag.dart';
import 'side_menu_drawer.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      drawer: const SideMenuDrawer(currentRoute: '/welcome'),
      appBar: AppTopBar(
        showBackButton: true,
        onBack: () => Navigator.pushReplacementNamed(context, '/splash'),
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
                    color: AppTheme.goldBorder,
                    width: 1.6,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.goldPrimary.withOpacity(0.18),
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
                    // Heading: Welcome to my family members
                    Text(
                      'Welcome to my\nfamily members',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.goldText,
                        height: 1.3,
                        shadows: [
                          Shadow(
                            color: AppTheme.goldPrimary.withOpacity(0.4),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Description text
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

                    // 3 Circular Flags Row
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
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: FittedBox(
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
                                      color: AppTheme.cyanNeon.withOpacity(0.6),
                                      blurRadius: 12,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                colors: [Color(0xFFFFD54F), Color(0xFFFF9800)],
                              ).createShader(bounds),
                              child: Text(
                                '& 4D',
                                style: GoogleFonts.rajdhani(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w900,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      color: AppTheme.goldPrimary.withOpacity(0.6),
                                      blurRadius: 12,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Thank you! VBR Prediction Analyst
                    Text(
                      'Thank you!\nVBR Prediction Analyst',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.goldText,
                        height: 1.3,
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Golden Action Button: LET'S GO! >>
                    Container(
                      width: double.infinity,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: AppTheme.goldGradient,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.goldPrimary.withOpacity(0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(25),
                          onTap: () {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (ctx) => DisclaimerDialog(
                                onAgree: () {
                                  Navigator.of(ctx).pop();
                                  Navigator.pushNamed(context, '/select-country');
                                },
                                onCancel: () {
                                  Navigator.of(ctx).pop();
                                },
                              ),
                            );
                          },
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "LET'S GO! >>",
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.0,
                                    color: const Color(0xFF1B1100),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Terms & Conditions Apply
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/terms'),
                      child: Text(
                        '*Terms & Conditions Apply',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: const Color(0xFF7E8EAA),
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
          size: 42,
          borderColor: AppTheme.goldLight,
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
