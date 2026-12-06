import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_banner_ad_widget.dart';
import '../../../core/widgets/app_loading_overlay.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/background_scaffold.dart';
import '../../../core/widgets/country_flag.dart';
import '../controllers/pool_controller.dart';

class PoolView extends GetView<PoolController> {
  const PoolView({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      appBar: const AppTopBar(
        showBackButton: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.refreshPrediction,
          color: AppColors.goldLight,
          backgroundColor: const Color(0xFF0D1E45),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Obx(() {
            final pred = controller.prediction.value;
            return Column(
              children: [
                // Country Banner: Singapore Pools
                Container(
                  margin: const EdgeInsets.only(top: 4, bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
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
                      const CountryFlagBadge(
                        country: CountryType.singapore,
                        size: 26,
                        borderColor: AppColors.goldLight,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        pred.countryName,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                // Date Pill (always driven by Admin Panel / Backend API)
                if (pred.date.isNotEmpty) _buildDatePill(pred.date),

                if (controller.isLoading.value && !controller.hasData) ...[
                  const AppLoadingIndicator(message: 'Loading predictions...'),
                ] else if (controller.errorMessage.value != null && !controller.hasData) ...[
                  const SizedBox(height: 16),
                  AppStateCard(
                    icon: Icons.cloud_off_rounded,
                    iconColor: const Color(0xFFE57373),
                    title: 'Failed to Load Predictions',
                    subtitle: controller.errorMessage.value!,
                    onRetry: () => controller.refreshPrediction(force: true),
                  ),
                ] else if (!controller.hasData) ...[
                  const SizedBox(height: 16),
                  AppStateCard(
                    icon: Icons.analytics_outlined,
                    title: 'No Predictions Published Yet',
                    subtitle: 'Singapore Pools predictions will appear here once published from the admin panel.',
                    onRetry: () => controller.refreshPrediction(force: true),
                    retryLabel: 'Refresh',
                  ),
                ] else ...[
                  if (controller.isLoading.value)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: LinearProgressIndicator(
                        color: AppColors.goldLight,
                        backgroundColor: Color(0xFF0E1F42),
                        minHeight: 2,
                      ),
                    ),
                  const SizedBox(height: 10),

                  // 3D Pill & 3D Numbers
                  if (controller.numbers3DList.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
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
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: controller.numbers3DList.map((numStr) {
                        return ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [Color(0xFFFFF9C4), Color(0xFFFFD54F), Color(0xFFFF9800)],
                          ).createShader(bounds),
                          child: Text(
                            numStr,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.rajdhani(
                              fontSize: controller.numbers3DList.length > 3 ? 28 : 36,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3.5,
                              color: Colors.white,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],

                  const SizedBox(height: 10),

                  // 4D Base Numbers Box
                  if (controller.baseNumbersList.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF0E1F42), Color(0xFF08142C)],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.cardBorderBlue,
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
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                            decoration: BoxDecoration(
                              gradient: AppColors.goldGradient,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '4D Base Numbers',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: controller.baseNumbersList.map((numberItem) {
                              return ConstrainedBox(
                                constraints: const BoxConstraints(minWidth: 64),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                  child: Text(
                                    numberItem,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.rajdhani(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.5,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                ],

                const SizedBox(height: 10),

                // VIP Number Watch Button
                _buildVipButton(onTap: controller.goToVipWatch),

                const SizedBox(height: 12),

                // Monthly Follow Number Button
                _buildMonthlyFollowButton(onTap: controller.goToMonthlyFollow),

                // Unused rectangular space: Banner Ad
                const SizedBox(height: 12),
                const AppBannerAdWidget(),
                const SizedBox(height: 16),
              ],
            );
          }),
        ),
      ),
    ),
  );
  }

  Widget _buildDatePill(String dateStr) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF07122A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.goldBorder.withOpacity(0.8), width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.calendar_today_rounded, size: 13, color: AppColors.goldLight),
          const SizedBox(width: 6),
          Text(
            dateStr,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.goldLight,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVipButton({required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(25),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0F2044), Color(0xFF081228)],
          ),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: AppColors.goldBorder,
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.goldPrimary.withOpacity(0.18),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.workspace_premium_rounded,
              color: AppColors.goldLight,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              'VIP Number Watch',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.goldLight,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.goldLight,
              size: 13,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyFollowButton({required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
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
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_month_rounded,
                  color: AppColors.goldLight,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  'Monthly and Weekly Follow Number  >',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.goldLight,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

