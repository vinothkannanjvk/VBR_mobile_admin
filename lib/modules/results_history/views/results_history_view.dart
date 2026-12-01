import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_loading_overlay.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/background_scaffold.dart';
import '../../../core/widgets/country_flag.dart';
import '../../../data/models/result_model.dart';
import '../controllers/results_history_controller.dart';

class ResultsHistoryView extends GetView<ResultsHistoryController> {
  const ResultsHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      showBottomBannerAd: true,
      appBar: const AppTopBar(
        title: 'Results History',
        showBackButton: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),

            // Segmented Control: Latest vs All
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFF09142A),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xFF1E3A70)),
              ),
              child: Obx(() => Row(
                children: [
                  Expanded(
                    child: _tabButton('Latest', 0, controller.selectedTab.value == 0),
                  ),
                  Expanded(
                    child: _tabButton('All', 1, controller.selectedTab.value == 1),
                  ),
                ],
              )),
            ),

            const SizedBox(height: 12),

            // If "All" tab selected, show filter chips row
            Obx(() {
              if (controller.selectedTab.value == 1) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _filterChip('All'),
                      _filterChip('Malaysia'),
                      _filterChip('Singapore'),
                      _filterChip('India'),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            }),

            const SizedBox(height: 8),

            // Results List
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => controller.refreshResults(force: true),
                color: AppColors.goldLight,
                backgroundColor: const Color(0xFF0D1E45),
                child: Obx(() {
                  final isLatest = controller.selectedTab.value == 0;
                  final items = isLatest ? controller.latestResults : controller.filteredAllResults;

                  if (controller.isLoading.value && items.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        AppLoadingIndicator(message: 'Loading results...'),
                      ],
                    );
                  }

                  if (controller.errorMessage.value != null && items.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                      children: [
                        AppStateCard(
                          icon: Icons.cloud_off_rounded,
                          iconColor: const Color(0xFFE57373),
                          title: 'Failed to Load Results',
                          subtitle: controller.errorMessage.value!,
                          onRetry: () => controller.refreshResults(force: true),
                        ),
                      ],
                    );
                  }

                  if (items.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                      children: [
                        AppStateCard(
                          icon: Icons.history_toggle_off_rounded,
                          title: 'No Results Available Yet',
                          subtitle: 'Official draw results published from the admin panel will appear here.',
                          onRetry: () => controller.refreshResults(force: true),
                          retryLabel: 'Refresh',
                        ),
                      ],
                    );
                  }

                  return ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                    itemCount: items.length + (isLatest ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (isLatest && index == items.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 16, bottom: 20),
                          child: Center(
                            child: InkWell(
                              onTap: () => controller.switchTab(1),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF0E1E42), Color(0xFF081228)],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppColors.goldBorder, width: 1.2),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'View More',
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.goldLight,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 16,
                                      color: AppColors.goldLight,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }

                      final item = items[index];
                      return _resultCard(item);
                    },
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(String text, int index, bool isSelected) {
    return GestureDetector(
      onTap: () => controller.switchTab(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1E3A70) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xFF193D7A), Color(0xFF0F2650)],
                )
              : null,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.cyanNeon.withOpacity(0.2),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? Colors.white : Colors.white60,
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterChip(String label) {
    return Obx(() {
      final isSelected = controller.selectedCountryFilter.value == label;
      return GestureDetector(
        onTap: () => controller.setFilter(label),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF193D7A) : const Color(0xFF0A1428),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppColors.goldBorder : const Color(0xFF1B2E56),
              width: 1.0,
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? AppColors.goldLight : Colors.white60,
            ),
          ),
        ),
      );
    });
  }

  Widget _resultCard(ResultModel item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0E1E42), Color(0xFF08132A)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.cardBorderBlue,
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CountryFlagBadge(
            country: item.country,
            size: 34,
            borderColor: AppColors.goldLight,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.date,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: const Color(0xFF8CA3C7),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF09142A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.goldBorder.withOpacity(0.7), width: 1.0),
            ),
            child: Text(
              item.prize,
              style: GoogleFonts.rajdhani(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.goldLight,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
