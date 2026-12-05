import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_banner_ad_widget.dart';
import '../../../core/widgets/app_loading_overlay.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/background_scaffold.dart';
import '../../../core/widgets/country_flag.dart';
import '../controllers/vip_watch_controller.dart';

class VipWatchView extends GetView<VipWatchController> {
  const VipWatchView({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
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
                color: AppColors.goldLight,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'VIP Number Watch',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.goldLight,
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.refreshVipData,
          color: AppColors.goldLight,
          backgroundColor: const Color(0xFF0D1E45),
          child: Obx(() {
            if (controller.isLoading.value && !controller.hasData) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  AppLoadingIndicator(message: 'Loading VIP numbers...'),
                ],
              );
            }

            if (controller.errorMessage.value != null && !controller.hasData) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                children: [
                  AppStateCard(
                    icon: Icons.cloud_off_rounded,
                    iconColor: const Color(0xFFE57373),
                    title: 'Failed to Load VIP Numbers',
                    subtitle: controller.errorMessage.value!,
                    onRetry: controller.refreshVipData,
                  ),
                  const SizedBox(height: 12),
                  const AppBannerAdWidget(),
                ],
              );
            }

            if (!controller.hasData) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                children: [
                  AppStateCard(
                    icon: Icons.workspace_premium_outlined,
                    title: 'No VIP Numbers Published Yet',
                    subtitle: 'VIP numbers for ${controller.countryName.value} will appear here once published from the admin panel.',
                    onRetry: controller.refreshVipData,
                    retryLabel: 'Refresh',
                  ),
                  const SizedBox(height: 12),
                  const AppBannerAdWidget(),
                ],
              );
            }

            final isIndia = controller.selectedCountry.value == CountryType.india;
            if (isIndia) {
              return _buildIndiaVipBody();
            }

            final isMalaysia = controller.selectedCountry.value == CountryType.malaysia;

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (controller.isLoading.value)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: LinearProgressIndicator(
                        color: AppColors.goldLight,
                        backgroundColor: Color(0xFF0E1F42),
                        minHeight: 2,
                      ),
                    ),
                  // 1. Country Banner & Selected Segment Name (Other 2 segments removed)
                  _buildCountryHeader(isMalaysia),

                  if (controller.date.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    // 2. Date Pill
                    _buildDatePill(controller.date),
                  ],

                  const SizedBox(height: 16),

                  // 3. Today Focus Number Box
                  _buildTodayFocusBox(),

                  // Unused rectangular space: Banner Ad
                  const SizedBox(height: 12),
                  const AppBannerAdWidget(),
                  const SizedBox(height: 16),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  /// Country header showing the active country banner pill and ONLY the selected
  /// segment name with a slightly larger, bold font and an attractive border.
  Widget _buildCountryHeader(bool isMalaysia) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F224D), Color(0xFF081430)],
            ),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: AppColors.goldBorder,
              width: 1.5,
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
                country: controller.selectedCountry.value,
                size: 24,
                borderColor: AppColors.goldLight,
              ),
              const SizedBox(width: 10),
              Text(
                controller.countryName.value,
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
          // Only the selected segment name with a slightly larger, bold font and attractive border
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0E224E), Color(0xFF071430)],
              ),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: AppColors.goldBorder,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldPrimary.withOpacity(0.25),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Text(
              controller.segmentDisplayName,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.goldLight,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// Date pill (unchanged)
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
            color: AppColors.goldLight,
          ),
          const SizedBox(width: 8),
          Text(
            dateStr,
            style: GoogleFonts.rajdhani(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.goldLight,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  /// Today Focus Number Box (unchanged)
  Widget _buildTodayFocusBox() {
    return Container(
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
          color: AppColors.goldBorder,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.goldPrimary.withOpacity(0.25),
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
              gradient: AppColors.goldGradient,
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
            controller.todayFocusLabel,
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
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                controller.todayFocusNumber,
                textAlign: TextAlign.center,
                style: GoogleFonts.rajdhani(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4.0,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// India VIP Screen Body - Exact mirror of the reference design
  Widget _buildIndiaVipBody() {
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
                color: AppColors.goldBorder,
                width: 2.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldPrimary.withOpacity(0.35),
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
                  color: AppColors.goldLight,
                  size: 28,
                ),
                const SizedBox(height: 2),
                Text(
                  'VIP',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppColors.goldLight,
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

          if (controller.indiaVipDate.isNotEmpty) ...[
            const SizedBox(height: 22),

            // Date Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF071228),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: AppColors.goldBorder,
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
                      color: AppColors.goldLight,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      controller.indiaVipDate,
                      style: GoogleFonts.rajdhani(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: AppColors.goldLight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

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
                color: AppColors.goldBorder,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldPrimary.withOpacity(0.2),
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
                          gradient: AppColors.goldGradient,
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
                    gradient: AppColors.goldGradient,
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
                        number: controller.indiaAllBoard,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildIndiaGridBox(
                        title: 'ABC',
                        number: controller.indiaAbc,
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
                        number: controller.indiaAbAcBc,
                        isSmallFont: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildIndiaGridBox(
                        title: '4D',
                        number: controller.india4D,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Unused rectangular space: Banner Ad
          const SizedBox(height: 16),
          const AppBannerAdWidget(),
          const SizedBox(height: 16),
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
          color: AppColors.goldBorder.withOpacity(0.9),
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
                color: AppColors.goldLight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
