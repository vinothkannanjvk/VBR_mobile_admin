import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/background_scaffold.dart';
import '../widgets/app_top_bar.dart';
import 'side_menu_drawer.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final terms = [
      '1. This app is for informational and entertainment purposes only.',
      '2. We do not guarantee any winning results.',
      '3. Users are responsible for their own decisions.',
      '4. The content may be updated without prior notice.',
    ];

    return BackgroundScaffold(
      drawer: const SideMenuDrawer(currentRoute: '/terms'),
      appBar: AppTopBar(
        title: 'Terms & Conditions',
        showBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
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
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: terms.map((term) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Text(
                        term,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: const Color(0xFFC7D7F0),
                          height: 1.5,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

