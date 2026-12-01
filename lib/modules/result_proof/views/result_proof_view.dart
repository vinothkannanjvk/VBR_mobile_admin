import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_banner_ad_widget.dart';
import '../../../core/widgets/app_loading_overlay.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/background_scaffold.dart';
import '../../../core/widgets/country_flag.dart';
import '../../../core/widgets/fullscreen_image_viewer.dart';
import '../../../core/widgets/safe_image_display.dart';
import '../controllers/result_proof_controller.dart';

class ResultProofView extends GetView<ResultProofController> {
  const ResultProofView({super.key});

  CountryType? _getCountryType(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('singapore')) return CountryType.singapore;
    if (lower.contains('india') || lower.contains('kerala')) return CountryType.india;
    if (lower.contains('malaysia')) return CountryType.malaysia;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      appBar: const AppTopBar(
        title: 'Result Proof',
        showBackButton: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.goldLight,
          backgroundColor: const Color(0xFF091738),
          onRefresh: controller.refreshProofs,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    border: Border.all(color: AppColors.goldBorder, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.goldPrimary.withOpacity(0.2),
                        blurRadius: 16,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.emoji_events_rounded, color: AppColors.goldLight, size: 48),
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
                                color: AppColors.goldLight,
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

                const SizedBox(height: 14),

                // Country Filter Selector Chips
                Obx(() {
                  final active = controller.selectedCountry.value;
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildCountryChip('All', null, active == 'All'),
                        const SizedBox(width: 8),
                        _buildCountryChip('Malaysia', CountryType.malaysia, active == 'Malaysia'),
                        const SizedBox(width: 8),
                        _buildCountryChip('Singapore', CountryType.singapore, active == 'Singapore'),
                        const SizedBox(width: 8),
                        _buildCountryChip('India', CountryType.india, active == 'India'),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 18),

                // Proof Cards List
                Obx(() {
                  if (controller.isLoading.value && controller.proofs.isEmpty) {
                    return const AppLoadingIndicator(message: 'Loading winning proofs...');
                  }

                  if (controller.errorMessage.value != null && controller.proofs.isEmpty) {
                    return AppStateCard(
                      icon: Icons.cloud_off_rounded,
                      iconColor: const Color(0xFFE57373),
                      title: 'Failed to Load Proofs',
                      subtitle: controller.errorMessage.value!,
                      onRetry: () => controller.refreshProofs(force: true),
                    );
                  }

                  final list = controller.filteredProofs;

                  if (list.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF091428),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF1E3A70), width: 1.2),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.image_not_supported_outlined,
                            size: 52,
                            color: AppColors.goldLight,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No Proof Images for ${controller.selectedCountry.value}',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Official winning proof images uploaded through the Admin Panel will appear here automatically.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF8CA3C7),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: list.map((proof) => _buildProofCard(context, proof)).toList(),
                  );
                }),

                // Unused rectangular space: Banner Ad below proof cards
                const SizedBox(height: 12),
                const AppBannerAdWidget(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCountryChip(String label, CountryType? type, bool isSelected) {
    return InkWell(
      onTap: () => controller.filterByCountry(label),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF132B5C) : const Color(0xFF081430),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.goldLight : const Color(0xFF1E3A70),
            width: isSelected ? 1.4 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.goldPrimary.withOpacity(0.25),
                    blurRadius: 8,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (type != null) ...[
              CountryFlagBadge(country: type, size: 16),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? AppColors.goldLight : const Color(0xFF8CA3C7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProofCard(BuildContext context, Map<String, dynamic> proof) {
    final proofUrl = (proof['proofUrl'] ?? proof['proof_url'] ?? '').toString();
    final docName = (proof['documentName'] ?? proof['document_name'] ?? '').toString();
    final market = (proof['market'] ?? 'Draw Result').toString();
    final status = (proof['status'] ?? 'VERIFIED HIT').toString();
    final date = (proof['date'] ?? '').toString();
    final predicted = (proof['predicted'] ?? '').toString();
    final result = (proof['result'] ?? '').toString();

    Color badgeColor = AppColors.goldLight;
    if (proof['badgeColor'] is Color) {
      badgeColor = proof['badgeColor'] as Color;
    } else if (proof['badgeColor'] is int) {
      badgeColor = Color(proof['badgeColor'] as int);
    }

    final countryType = _getCountryType(proof['country']?.toString() ?? market);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
          // Header Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    if (countryType != null) ...[
                      CountryFlagBadge(country: countryType, size: 18),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Text(
                        market,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: badgeColor,
                    width: 1.0,
                  ),
                ),
                child: Text(
                  status,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Numbers Summary
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Predicted: ',
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70),
                  ),
                  Text(
                    predicted,
                    style: GoogleFonts.rajdhani(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.cyanNeon,
                    ),
                  ),
                ],
              ),
              Text(
                result,
                style: GoogleFonts.rajdhani(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.goldLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            date,
            style: GoogleFonts.poppins(fontSize: 10, color: const Color(0xFF6B82A8)),
          ),

          // Image Display (If uploaded)
          if (proofUrl.isNotEmpty) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () {
                FullScreenImageViewer.show(
                  context,
                  imageUrl: proofUrl,
                  title: market,
                  subtitle: docName.isNotEmpty ? docName : 'Official Winning Result Document',
                );
              },
              child: Container(
                height: 190,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF040A1A),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF1B366B), width: 1.0),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      _buildDynamicImage(proofUrl, market),
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.75),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: AppColors.cyanNeon.withOpacity(0.6), width: 0.8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.zoom_in, size: 12, color: AppColors.cyanNeon),
                              const SizedBox(width: 4),
                              Text(
                                'Tap to Zoom',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDynamicImage(String path, String label) {
    if (path.trim().isEmpty) return _buildPlaceholder(label);
    return SafeImageDisplay(
      imagePath: path,
      fit: BoxFit.contain,
      placeholderBuilder: (context) => _buildPlaceholder(label),
      errorBuilder: (context, error) => _buildPlaceholder(label),
    );
  }

  Widget _buildPlaceholder(String label) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.image_outlined, size: 36, color: Color(0xFF4A6590)),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF8CA3C7)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
