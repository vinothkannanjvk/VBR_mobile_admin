import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/background_scaffold.dart';
import '../widgets/app_top_bar.dart';
import 'side_menu_drawer.dart';

class ResultProofScreen extends StatelessWidget {
  const ResultProofScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final proofs = [
      {
        'date': '15 Nov 2025',
        'market': 'Malaysia 4D (Magnum)',
        'predicted': '1234',
        'result': '1st Prize: 1234',
        'status': '100% DIRECT HIT',
        'badgeColor': const Color(0xFF00E676),
      },
      {
        'date': '14 Nov 2025',
        'market': 'Singapore Pools (4D)',
        'predicted': '5678',
        'result': '1st Prize: 5678',
        'status': 'EXACT MATCH',
        'badgeColor': const Color(0xFF00E5FF),
      },
      {
        'date': '13 Nov 2025',
        'market': 'Kerala Dear Lottery',
        'predicted': '9876',
        'result': 'Super Prize: 9876',
        'status': 'JACKPOT HIT',
        'badgeColor': AppTheme.goldLight,
      },
      {
        'date': '12 Nov 2025',
        'market': 'Sports Toto 4D',
        'predicted': '9087',
        'result': 'Top Focus: 9087',
        'status': 'VIP HIT',
        'badgeColor': const Color(0xFFFFD54F),
      },
    ];

    return BackgroundScaffold(
      drawer: const SideMenuDrawer(currentRoute: '/result-proof'),
      appBar: AppTopBar(
        title: 'Result Proof',
        showBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Column(
            children: [
              // Golden Trophy Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF102652), Color(0xFF081530)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.goldBorder, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.goldPrimary.withOpacity(0.2),
                      blurRadius: 16,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events_rounded, color: AppTheme.goldLight, size: 48),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Verified Winning Proofs',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.goldLight,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Daily authentic winning prediction proofs certified by VBR Analyst.',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: const Color(0xFFB0C5E5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Proof Cards
              ...proofs.map((proof) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0E1F42), Color(0xFF091428)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF1E3A70), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              proof['market'] as String,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: (proof['badgeColor'] as Color).withOpacity(0.18),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: proof['badgeColor'] as Color,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              proof['status'] as String,
                              style: GoogleFonts.rajdhani(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: proof['badgeColor'] as Color,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Date: ${proof['date']}',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: const Color(0xFF8CA3C7),
                              ),
                            ),
                          ),
                          Text(
                            proof['result'] as String,
                            style: GoogleFonts.rajdhani(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.goldLight,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
