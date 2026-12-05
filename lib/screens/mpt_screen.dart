import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_constants.dart';
import '../core/services/ad_service.dart';
import '../theme/app_theme.dart';
import '../widgets/background_scaffold.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/country_flag.dart';
import 'side_menu_drawer.dart';

class MptScreen extends StatelessWidget {
  final String? segment;

  const MptScreen({super.key, this.segment});

  String _resolveSegment(BuildContext context) {
    if (segment != null && segment!.isNotEmpty) return segment!;
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    if (routeArgs is Map && routeArgs['segment'] != null) {
      return routeArgs['segment'].toString();
    }
    if (Get.arguments is Map && (Get.arguments as Map)['segment'] != null) {
      return (Get.arguments as Map)['segment'].toString();
    }
    return 'mpt';
  }

  String _segmentTitle(String seg) {
    switch (seg) {
      case 'daily_draw':
        return 'Daily Draw Grand Dragon / 9 Lotto';
      case 'east_malaysia':
        return 'Sabah 88, Sarawak, Sandakan';
      case 'mpt':
      default:
        return 'Magnum, Da Ma Cai, Sports Toto, MPT';
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeSegment = _resolveSegment(context);
    final baseNumbers = [
      '0875', '9081', '7806',
      '1780', '7820', '3807',
      '8704'
    ];

    return BackgroundScaffold(
      drawer: const SideMenuDrawer(currentRoute: '/mpt-screen'),
      appBar: AppTopBar(
        showBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            children: [
              // Country Banner: Malaysia
              Container(
                margin: const EdgeInsets.only(top: 4, bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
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
                      country: CountryType.malaysia,
                      size: 26,
                      borderColor: AppTheme.goldLight,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Malaysia',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              // Selected segment name directly below Malaysia heading
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0E224E), Color(0xFF071430)],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: AppTheme.goldBorder,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.goldPrimary.withOpacity(0.25),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Text(
                    _segmentTitle(activeSegment),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.goldLight,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ),

              // Date Pill
              _buildDatePill(AppConstants.currentDateStr),

              const SizedBox(height: 10),

              // 3D Pill & 3D Number
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  gradient: AppTheme.goldGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '3D',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFFFFF9C4), Color(0xFFFFD54F), Color(0xFFFF9800)],
                ).createShader(bounds),
                child: Text(
                  '087',
                  style: GoogleFonts.rajdhani(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4.0,
                    color: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // 4D Base Number Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0E1F42), Color(0xFF08142C)],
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
                    // Section Title Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: AppTheme.goldGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '4D Base Number',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Grid of Numbers
                    Wrap(
                      spacing: 16,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: baseNumbers.map((numberItem) {
                        return Container(
                          width: 80,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          alignment: Alignment.center,
                          child: Text(
                            numberItem,
                            style: GoogleFonts.rajdhani(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2,
                              color: Colors.white,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // VIP Number Watch Pill Button
              InkWell(
                onTap: () {
                  final adService = Get.isRegistered<IAdService>()
                      ? Get.find<IAdService>()
                      : (Get.isRegistered<AdService>() ? Get.find<AdService>() : null);
                  if (adService != null) {
                    adService.showInterstitialAd(
                      onComplete: () {
                        Navigator.pushNamed(context, '/vip-watch', arguments: {'country': 'malaysia', 'segment': activeSegment});
                        adService.loadInterstitialAd();
                      },
                    );
                  } else {
                    Navigator.pushNamed(context, '/vip-watch', arguments: {'country': 'malaysia', 'segment': activeSegment});
                  }
                },
                borderRadius: BorderRadius.circular(30),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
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
                        color: AppTheme.goldPrimary.withOpacity(0.18),
                        blurRadius: 8,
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

              const SizedBox(height: 12),

              // Monthly Follow Number Button
              InkWell(
                onTap: () {
                  final adService = Get.isRegistered<IAdService>()
                      ? Get.find<IAdService>()
                      : (Get.isRegistered<AdService>() ? Get.find<AdService>() : null);
                  void navigate() {
                    Navigator.pushNamed(context, '/monthly-follow', arguments: {
                      'country': 'malaysia',
                      'segment': activeSegment,
                      'segmentName': _segmentTitle(activeSegment),
                    });
                  }
                  if (adService != null) {
                    adService.showInterstitialAd(onComplete: navigate);
                  } else {
                    navigate();
                  }
                },
                borderRadius: BorderRadius.circular(30),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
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
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.calendar_month_rounded,
                            color: AppTheme.goldLight,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Monthly and Weekly Follow Number  >',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.goldLight,
                            ),
                          ),
                        ],
                      ),
                    ),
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
