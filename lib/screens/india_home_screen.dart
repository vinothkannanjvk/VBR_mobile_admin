import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/background_scaffold.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/country_flag.dart';
import 'side_menu_drawer.dart';

class IndiaHomeScreen extends StatelessWidget {
  const IndiaHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      drawer: const SideMenuDrawer(currentRoute: '/india-home'),
      appBar: AppTopBar(
        showBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              // Country Banner: India
              Container(
                margin: const EdgeInsets.only(top: 6, bottom: 28),
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F224D), Color(0xFF081430)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: AppTheme.goldBorder,
                    width: 1.5,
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
                    const CountryFlagBadge(
                      country: CountryType.india,
                      size: 26,
                      borderColor: AppTheme.goldLight,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'India',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              // Kerala Dear Guessing Card
              InkWell(
                onTap: () => Navigator.pushNamed(context, '/kerala-guessing'),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 26),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0E1E42), Color(0xFF08132A)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppTheme.goldBorder,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.goldPrimary.withOpacity(0.22),
                        blurRadius: 16,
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
                      // Lottery Ticket Golden Icon
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF09142E),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.goldLight, width: 1.4),
                        ),
                        child: const Icon(
                          Icons.confirmation_number_rounded,
                          size: 38,
                          color: AppTheme.goldLight,
                        ),
                      ),
                      const SizedBox(width: 18),
                      // Text
                      Expanded(
                        child: Text(
                          'Kerala Dear\nGuessing',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.goldLight,
                            height: 1.25,
                            shadows: [
                              Shadow(
                                color: AppTheme.goldPrimary.withOpacity(0.4),
                                blurRadius: 6,
                              ),
                            ],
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
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

