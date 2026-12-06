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
import '../controllers/monthly_follow_controller.dart';

class MonthlyFollowView extends GetView<MonthlyFollowController> {
  const MonthlyFollowView({super.key});

  CountryType _getCountryType(String country) {
    final lower = country.toLowerCase();
    if (lower.contains('singapore')) return CountryType.singapore;
    if (lower.contains('india') || lower.contains('kerala')) return CountryType.india;
    return CountryType.malaysia;
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      appBar: const AppTopBar(
        title: 'Monthly Follow Number',
        showBackButton: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.refreshMonthlyFollow,
          color: AppColors.goldLight,
          backgroundColor: const Color(0xFF0D1E45),
          child: Obx(() {
            final countryType = _getCountryType(controller.selectedCountry.value);
            final hasImage = controller.hasImage.value;
            final imagePath = controller.imageUrl.value;
            final images = controller.imageUrls.isNotEmpty
                ? controller.imageUrls.toList()
                : (hasImage && imagePath.isNotEmpty ? [imagePath] : const <String>[]);

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 1. Country & Dynamic Segment Name Pill with Attractive Border
                Container(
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
                      CountryFlagBadge(
                        country: countryType,
                        size: 22,
                        borderColor: AppColors.goldLight,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        controller.formattedCountryName,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // Selected Segment Name with bold font and attractive border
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
                    controller.segmentDisplayName.value,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.goldLight,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),

                if (controller.currentMonth.value.isNotEmpty) ...[
                  const SizedBox(height: 14),

                  // Month Selector
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF071430),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFF1E3A70), width: 1.1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.arrow_back_ios_rounded,
                            color: AppColors.goldLight,
                            size: 14,
                          ),
                          onPressed: controller.previousMonth,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          controller.currentMonth.value,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: AppColors.goldLight,
                            size: 14,
                          ),
                          onPressed: controller.nextMonth,
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // 2. Dynamic Monthly Follow Images Uploaded Through Admin Panel
                if (controller.isLoading.value && images.isEmpty) ...[
                  const AppLoadingIndicator(message: 'Loading Monthly Follow image...'),
                ] else if (controller.errorMessage.value != null && images.isEmpty) ...[
                  AppStateCard(
                    icon: Icons.cloud_off_rounded,
                    iconColor: const Color(0xFFE57373),
                    title: 'Failed to Load Image',
                    subtitle: controller.errorMessage.value!,
                    onRetry: controller.refreshMonthlyFollow,
                  ),
                ] else if (images.isNotEmpty) ...[
                  _MonthlyFollowGallery(
                    images: images,
                    segmentName: controller.segmentDisplayName.value,
                    buildDynamicImage: _buildDynamicImage,
                  ),
                ] else ...[
                  // Placeholder state when no image has been uploaded
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0F224D), Color(0xFF081430)],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.goldBorder.withOpacity(0.7),
                        width: 1.4,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.cloud_upload_outlined,
                          size: 56,
                          color: AppColors.goldLight,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'No Image Uploaded Yet',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'The Monthly Follow image for ${controller.segmentDisplayName.value} will appear here dynamically once uploaded from the admin panel.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFF8CA3C7),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Unused rectangular space: Banner Ad
                const SizedBox(height: 16),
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

  Widget _buildDynamicImage(String path) {
    if (path.trim().isEmpty) return _buildPlaceholder();
    return SafeImageDisplay(
      imagePath: path,
      fit: BoxFit.contain,
      placeholderBuilder: (context) => _buildPlaceholder(),
      errorBuilder: (context, error) => _buildPlaceholder(),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.image_outlined, size: 48, color: AppColors.goldLight),
          const SizedBox(height: 10),
          Text(
            'Monthly Follow Image',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.goldLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlyFollowGallery extends StatefulWidget {
  final List<String> images;
  final String segmentName;
  final Widget Function(String path) buildDynamicImage;

  const _MonthlyFollowGallery({
    required this.images,
    required this.segmentName,
    required this.buildDynamicImage,
  });

  @override
  State<_MonthlyFollowGallery> createState() => _MonthlyFollowGalleryState();
}

class _MonthlyFollowGalleryState extends State<_MonthlyFollowGallery> {
  late final PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void didUpdateWidget(covariant _MonthlyFollowGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_currentIndex >= widget.images.length && widget.images.isNotEmpty) {
      _currentIndex = 0;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasMultiple = widget.images.length > 1;
    final activeIdx = _currentIndex.clamp(0, widget.images.length - 1);

    return Column(
      children: [
        GestureDetector(
          onTap: () {
            FullScreenImageViewer.show(
              context,
              imageUrl: widget.images[activeIdx],
              imageUrls: widget.images,
              initialIndex: activeIdx,
              title: 'Monthly Follow Number',
              subtitle: widget.segmentName,
            );
          },
          child: Container(
            width: double.infinity,
            height: 400,
            decoration: BoxDecoration(
              color: const Color(0xFF060F24),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.goldBorder,
                width: 1.6,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldPrimary.withOpacity(0.25),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PageView.builder(
                    controller: _pageController,
                    itemCount: widget.images.length,
                    onPageChanged: (index) {
                      setState(() => _currentIndex = index);
                    },
                    itemBuilder: (context, index) {
                      return InteractiveViewer(
                        panEnabled: !hasMultiple,
                        minScale: 0.8,
                        maxScale: 3.5,
                        child: widget.buildDynamicImage(widget.images[index]),
                      );
                    },
                  ),
                  if (hasMultiple)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.75),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.cyanNeon.withOpacity(0.6), width: 1.0),
                        ),
                        child: Text(
                          '${activeIdx + 1} / ${widget.images.length}',
                          style: GoogleFonts.poppins(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.cyanNeon,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.75),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.goldLight.withOpacity(0.6), width: 1.0),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.zoom_in, size: 14, color: AppColors.goldLight),
                          const SizedBox(width: 4),
                          Text(
                            'Full Screen Zoom',
                            style: GoogleFonts.poppins(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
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
        if (hasMultiple) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ...List.generate(widget.images.length, (i) {
                final active = i == activeIdx;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 18 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: active ? AppColors.goldLight : const Color(0xFF2B4B85),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
              const SizedBox(width: 10),
              Text(
                'Swipe images',
                style: GoogleFonts.poppins(fontSize: 10.5, color: const Color(0xFF8CA3C7)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
