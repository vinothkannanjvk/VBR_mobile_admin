import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/background_scaffold.dart';
import '../widgets/app_top_bar.dart';
void showLogoutDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => const _LogoutDialogWidget(),
  );
}

class LogoutScreen extends StatelessWidget {
  const LogoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      appBar: AppTopBar(
        title: 'Logout',
        showBackButton: true,
        showMenuButton: false,
      ),
      body: const SafeArea(
        child: Center(
          child: _LogoutDialogWidget(isScreen: true),
        ),
      ),
    );
  }
}

class _LogoutDialogWidget extends StatelessWidget {
  final bool isScreen;

  const _LogoutDialogWidget({this.isScreen = false});

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: isScreen ? double.infinity : 320,
      margin: EdgeInsets.symmetric(horizontal: isScreen ? 24 : 0),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F224D), Color(0xFF081430)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppTheme.cardBorderBlue,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: AppTheme.cyanNeon.withOpacity(0.12),
            blurRadius: 20,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Circular Glowing Power/Logout Icon
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF081228),
              border: Border.all(color: AppTheme.cyanNeon, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.cyanNeon.withOpacity(0.35),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(
              Icons.power_settings_new_rounded,
              size: 38,
              color: AppTheme.cyanNeon,
            ),
          ),

          const SizedBox(height: 22),

          // Heading: Are you sure you want to logout?
          Text(
            'Are you sure you want to\nlogout?',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.35,
            ),
          ),

          const SizedBox(height: 26),

          // Primary Button: Yes, Logout
          Container(
            width: double.infinity,
            height: 46,
            decoration: BoxDecoration(
              gradient: AppTheme.goldGradient,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.goldPrimary.withOpacity(0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(25),
                onTap: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                  Navigator.of(context).pushNamedAndRemoveUntil('/welcome', (route) => false);
                },
                child: Center(
                  child: Text(
                    'Yes, Logout',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1B1100),
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Secondary Button: Cancel
          Container(
            width: double.infinity,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFF09142C),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: const Color(0xFF1E3A70)),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(25),
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Center(
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (isScreen) {
      return content;
    }

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: content,
    );
  }
}

