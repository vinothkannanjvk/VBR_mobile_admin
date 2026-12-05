import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_constants.dart';
import '../core/services/session_service.dart';
import '../theme/app_theme.dart';
import '../widgets/background_scaffold.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/country_flag.dart';
import 'side_menu_drawer.dart';

class VipWatchScreen extends StatefulWidget {
  final CountryType? country;

  const VipWatchScreen({super.key, this.country});

  @override
  State<VipWatchScreen> createState() => _VipWatchScreenState();
}

class _VipWatchScreenState extends State<VipWatchScreen> {
  String _selectedSegment = 'mpt';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final routeArgs = ModalRoute.of(context)?.settings.arguments ?? Get.arguments;
    if (routeArgs is Map && routeArgs['segment'] != null) {
      _selectedSegment = routeArgs['segment'].toString();
    } else if (Get.isRegistered<SessionService>()) {
      final savedSeg = Get.find<SessionService>().selectedSegment.value;
      if (savedSeg != null && savedSeg.isNotEmpty) {
        _selectedSegment = savedSeg;
      }
    }
  }

  CountryType _resolveCountry() {
    if (widget.country != null) return widget.country!;
    final routeArgs = ModalRoute.of(context)?.settings.arguments ?? Get.arguments;
    if (routeArgs is Map && routeArgs['country'] != null) {
      final c = routeArgs['country'].toString().toLowerCase();
      if (c.contains('singapore')) return CountryType.singapore;
      if (c.contains('india') || c.contains('kerala')) return CountryType.india;
      return CountryType.malaysia;
    }
    if (Get.isRegistered<SessionService>()) {
      final saved = Get.find<SessionService>().selectedCountry.value;
      if (saved != null) {
        if (saved.contains('singapore')) return CountryType.singapore;
        if (saved.contains('india') || saved.contains('kerala')) return CountryType.india;
        return CountryType.malaysia;
      }
    }
    return CountryType.malaysia;
  }

  String _countryName(CountryType c) {
    switch (c) {
      case CountryType.malaysia:
        return 'Malaysia';
      case CountryType.singapore:
        return 'Singapore';
      case CountryType.india:
        return 'India';
    }
  }

  String _segmentDisplayName() {
    switch (_selectedSegment) {
      case 'daily_draw':
        return 'Daily Draw Grand Dragon / 9 Lotto';
      case 'east_malaysia':
        return 'Sabah 88, Sarawak, Sandakan';
      case 'mpt':
      default:
        return 'Magnum, Da Ma Cai, Sports Toto, MPT';
    }
  }

  String _todayFocusLabel(CountryType c) {
    if (c == CountryType.singapore) return 'Singapore Pools';
    if (c == CountryType.india) return 'Kerala Dear';
    switch (_selectedSegment) {
      case 'daily_draw':
        return 'Grand Dragon / 9 Lotto';
      case 'east_malaysia':
        return 'Sabah 88 / Sarawak / Sandakan';
      case 'mpt':
      default:
        return 'MPT';
    }
  }

  String _todayFocusNumber(CountryType c) {
    if (c == CountryType.singapore) return '7806';
    if (c == CountryType.india) return '5192';
    switch (_selectedSegment) {
      case 'daily_draw':
        return '5678';
      case 'east_malaysia':
        return '4321';
      case 'mpt':
      default:
        return '9087';
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeCountry = _resolveCountry();
    final isMalaysia = activeCountry == CountryType.malaysia;
    final name = _countryName(activeCountry);

    return BackgroundScaffold(
      drawer: const SideMenuDrawer(currentRoute: '/vip-watch'),
      appBar: AppTopBar(
        showBackButton: true,
        showLogo: false,
        customCenter: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.workspace_premium_rounded,
                color: AppTheme.goldLight,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'VIP Number Watch',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.goldLight,
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: activeCountry == CountryType.india
            ? _buildIndiaVipBody(context, AppConstants.currentDateStr)
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
              // 1. Country Header & Selected Segment Name with Attractive Border
              Column(
                children: [
                  Container(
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
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CountryFlagBadge(
                          country: activeCountry,
                          size: 24,
                          borderColor: AppTheme.goldLight,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          name,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isMalaysia) ...[
                    const SizedBox(height: 10),
                    Container(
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
                        _segmentDisplayName(),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.goldLight,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 14),

              // 2. Date Pill (Unchanged)
              Container(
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
                      AppConstants.currentDateStr,
                      style: GoogleFonts.rajdhani(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.goldLight,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 3. Today Focus Number Box (Unchanged)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0E1E40), Color(0xFF081226)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppTheme.goldBorder,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.goldPrimary.withOpacity(0.25),
                      blurRadius: 14,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: AppTheme.goldGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Today Focus Number',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _todayFocusLabel(activeCountry),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFB0C4DE),
                      ),
                    ),
                    const SizedBox(height: 6),
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFFFF9C4), Color(0xFFFFD54F), Color(0xFFFF9800)],
                      ).createShader(bounds),
                      child: Text(
                        _todayFocusNumber(activeCountry),
                        style: GoogleFonts.rajdhani(
                          fontSize: 48,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 4.0,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  /// India VIP Screen Body - Exact mirror of the reference design
  Widget _buildIndiaVipBody(BuildContext context, String date) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 10),

          // VIP Shield Crest Badge
          Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0F224D), Color(0xFF081430)],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
                bottomLeft: Radius.circular(42),
                bottomRight: Radius.circular(42),
              ),
              border: Border.all(
                color: AppTheme.goldBorder,
                width: 2.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.goldPrimary.withOpacity(0.35),
                  blurRadius: 18,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.workspace_premium_rounded,
                  color: AppTheme.goldLight,
                  size: 28,
                ),
                const SizedBox(height: 2),
                Text(
                  'VIP',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.goldLight,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Title & Subtitle
          Text(
            'Exclusive VIP Numbers\nfor Today\'s Draw',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Special Formula Predictions',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF8A9EBF),
            ),
          ),

          const SizedBox(height: 22),

          // Date Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF071228),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: AppTheme.goldBorder,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.calendar_month_rounded,
                    color: AppTheme.goldLight,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    date.isNotEmpty ? date : AppConstants.currentDateStr,
                    style: GoogleFonts.rajdhani(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      color: AppTheme.goldLight,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Dear and Kerala Card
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
                color: AppTheme.goldBorder,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.goldPrimary.withOpacity(0.2),
                  blurRadius: 14,
                  spreadRadius: 1,
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                // Top row: Title and ★ VIP badge
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Center(
                      child: Text(
                        'Dear and Kerala',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          gradient: AppTheme.goldGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: Colors.black,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'VIP',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // "All show match" pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  decoration: BoxDecoration(
                    gradient: AppTheme.goldGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'All show match',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // 2x2 Grid
                Row(
                  children: [
                    Expanded(
                      child: _buildIndiaGridBox(
                        title: 'All Board',
                        number: '0',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildIndiaGridBox(
                        title: 'ABC',
                        number: '140',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildIndiaGridBox(
                        title: 'AB / AC / BC',
                        number: '10, 14, 40',
                        isSmallFont: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildIndiaGridBox(
                        title: '4D',
                        number: '3140',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildIndiaGridBox({
    required String title,
    required String number,
    bool isSmallFont = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF081226),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.goldBorder.withOpacity(0.9),
          width: 1.2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              number,
              textAlign: TextAlign.center,
              style: GoogleFonts.rajdhani(
                fontSize: isSmallFont ? 26 : 38,
                fontWeight: FontWeight.bold,
                letterSpacing: isSmallFont ? 1.0 : 2.0,
                color: AppTheme.goldLight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
