import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/country_flag.dart';
import '../../../../core/widgets/fullscreen_image_viewer.dart';
import '../../../../core/widgets/safe_image_display.dart';
import '../../controllers/admin_controller.dart';
import '../../widgets/admin_common_widgets.dart';

class AdminWeeklyMonthlyFollowScreen extends StatelessWidget {
  final AdminController controller;

  const AdminWeeklyMonthlyFollowScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminCard(
            title: 'Weekly and Monthly Follow Number',
            trailing: Obx(() {
              final isMalaysia = controller.selectedFollowCountry.value == 'Malaysia';
              final key = isMalaysia
                  ? (controller.selectedFollowMalaysiaSegment.value == 'all'
                      ? 'Malaysia_daily_draw'
                      : 'Malaysia_${controller.selectedFollowMalaysiaSegment.value}')
                  : controller.selectedFollowCountry.value;
              final hasImg = controller.hasFollowImageFor(key);
              return AdminStatusBadge(
                status: hasImg ? 'Published' : 'Draft',
              );
            }),
            child: Obx(() {
              final selectedCountry = controller.selectedFollowCountry.value;
              final isMalaysia = selectedCountry == 'Malaysia';

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Country Selector
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Country',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFC7D7F0),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            AdminCountryChip(
                              label: 'Malaysia',
                              countryType: CountryType.malaysia,
                              isSelected: isMalaysia,
                              onTap: () => controller.setFollowCountry('Malaysia'),
                            ),
                            AdminCountryChip(
                              label: 'Singapore',
                              countryType: CountryType.singapore,
                              isSelected: selectedCountry == 'Singapore',
                              onTap: () => controller.setFollowCountry('Singapore'),
                            ),
                            AdminCountryChip(
                              label: 'India',
                              countryType: CountryType.india,
                              isSelected: selectedCountry == 'India',
                              onTap: () => controller.setFollowCountry('India'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Malaysia: 3 Segments Filter Chips
                  if (isMalaysia) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF071430),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF1B366B), width: 1.1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.layers_outlined, size: 16, color: AppColors.cyanNeon),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Malaysia Segments (3 Mobile App Segments)',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Manage the Weekly and Monthly Follow Number target image across Malaysia segments.',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: const Color(0xFF8CA3C7),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildSegmentFilterChip(
                                id: 'all',
                                label: 'All Segments (3)',
                                isSelected: controller.selectedFollowMalaysiaSegment.value == 'all',
                                onTap: () => controller.setFollowMalaysiaSegment('all'),
                              ),
                              _buildSegmentFilterChip(
                                id: 'mpt',
                                label: 'Segment 1 • MPT / Magnum / Toto',
                                isSelected: controller.selectedFollowMalaysiaSegment.value == 'mpt',
                                onTap: () => controller.setFollowMalaysiaSegment('mpt'),
                              ),
                              _buildSegmentFilterChip(
                                id: 'daily_draw',
                                label: 'Segment 2 • Grand Dragon / 9 Lotto',
                                isSelected: controller.selectedFollowMalaysiaSegment.value == 'daily_draw',
                                onTap: () => controller.setFollowMalaysiaSegment('daily_draw'),
                              ),
                              _buildSegmentFilterChip(
                                id: 'east_malaysia',
                                label: 'Segment 3 • Sabah 88 / Sarawak / Sandakan',
                                isSelected: controller.selectedFollowMalaysiaSegment.value == 'east_malaysia',
                                onTap: () => controller.setFollowMalaysiaSegment('east_malaysia'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],

                  // Information Banner
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0F2552), Color(0xFF081432)],
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF204585), width: 1.0),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.image_outlined,
                          color: AppColors.goldPrimary,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Weekly and Monthly Follow Number Image Management',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.goldLight,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Upload, preview, replace, and save images displayed when mobile app users tap the "Monthly and Weekly Follow Number" button.',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: const Color(0xFF8CA3C7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Image Upload & Preview Cards
                  if (isMalaysia) ...[
                    ..._buildMalaysiaFollowCards(),
                  ] else if (selectedCountry == 'Singapore') ...[
                    _buildFollowCard(
                      keyName: 'Singapore',
                      title: 'Singapore Pools',
                      subtitle: 'Weekly & Monthly Follow Number image for Singapore Pools',
                      countryType: CountryType.singapore,
                    ),
                  ] else ...[
                    _buildFollowCard(
                      keyName: 'India',
                      title: 'Kerala & Dear Lottery',
                      subtitle: 'Weekly & Monthly Follow Number image for India',
                      countryType: CountryType.india,
                    ),
                  ],
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildMalaysiaFollowCards() {
    final seg = controller.selectedFollowMalaysiaSegment.value;
    final List<Widget> widgets = [];

    if (seg == 'all' || seg == 'mpt') {
      widgets.add(
        _buildFollowCard(
          keyName: 'Malaysia_mpt',
          title: 'Magnum, Da Ma Cai, Sports Toto, MPT',
          subtitle: 'Segment 1 • Official Weekly and Monthly Follow Number target image',
          countryType: CountryType.malaysia,
          segmentNumberTag: 'Segment 1',
        ),
      );
      if (seg == 'all') widgets.add(const SizedBox(height: 18));
    }

    if (seg == 'all' || seg == 'daily_draw') {
      widgets.add(
        _buildFollowCard(
          keyName: 'Malaysia_daily_draw',
          title: 'Daily Draw Grand Dragon / 9 Lotto',
          subtitle: 'Segment 2 • Official Weekly and Monthly Follow Number target image',
          countryType: CountryType.malaysia,
          segmentNumberTag: 'Segment 2',
        ),
      );
      if (seg == 'all') widgets.add(const SizedBox(height: 18));
    }

    if (seg == 'all' || seg == 'east_malaysia') {
      widgets.add(
        _buildFollowCard(
          keyName: 'Malaysia_east_malaysia',
          title: 'Sabah 88, Sarawak, Sandakan',
          subtitle: 'Segment 3 • Official Weekly and Monthly Follow Number target image',
          countryType: CountryType.malaysia,
          segmentNumberTag: 'Segment 3',
        ),
      );
    }

    return widgets;
  }

  Widget _buildFollowCard({
    required String keyName,
    required String title,
    required String subtitle,
    required CountryType countryType,
    String? segmentNumberTag,
  }) {
    return Obx(() {
      final hasImage = controller.hasFollowImageFor(keyName);
      final imageUrl = controller.getFollowImageUrlFor(keyName);
      final docName = controller.getFollowDocNameFor(keyName);
      final isUploading = controller.isUploadingFollowImage[keyName] ?? false;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF081534),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasImage ? AppColors.cyanNeon.withOpacity(0.5) : const Color(0xFF1B366B),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Bar
            LayoutBuilder(
              builder: (context, constraints) {
                final stackHeader = constraints.maxWidth < 480;
                final statusBadge = Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: hasImage
                        ? AppColors.success.withOpacity(0.18)
                        : const Color(0xFF1E365E),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: hasImage ? AppColors.success : const Color(0xFF2E4E85),
                      width: 0.9,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        hasImage ? Icons.check_circle_outline : Icons.pending_outlined,
                        size: 12,
                        color: hasImage ? AppColors.success : const Color(0xFF8CA3C7),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        hasImage ? 'Image Active' : 'No Image',
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: hasImage ? AppColors.success : const Color(0xFF8CA3C7),
                        ),
                      ),
                    ],
                  ),
                );
                final segmentBadge = segmentNumberTag != null
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF132B5C),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppColors.cyanNeon.withOpacity(0.7), width: 0.9),
                        ),
                        child: Text(
                          segmentNumberTag,
                          style: GoogleFonts.poppins(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.cyanNeon,
                          ),
                        ),
                      )
                    : null;

                if (stackHeader) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                CountryFlagBadge(country: countryType, size: 20),
                                ?segmentBadge,
                              ],
                            ),
                            statusBadge,
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          color: const Color(0xFF8CA3C7),
                        ),
                      ),
                    ],
                  );
                }

                return Row(
                  children: [
                    CountryFlagBadge(country: countryType, size: 20),
                    const SizedBox(width: 10),
                    if (segmentBadge != null) ...[
                      segmentBadge,
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            subtitle,
                            style: GoogleFonts.poppins(
                              fontSize: 10.5,
                              color: const Color(0xFF8CA3C7),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    statusBadge,
                  ],
                );
              },
            ),
            const SizedBox(height: 14),

            // Preview or Upload Dropzone Box
            if (isUploading)
              Container(
                height: 220,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF040A1A),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.cyanNeon.withOpacity(0.5), width: 1.0),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: AppColors.cyanNeon),
                    const SizedBox(height: 12),
                    Text(
                      'Uploading & Synchronizing image...',
                      style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70),
                    ),
                  ],
                ),
              )
            else if (hasImage) ...[
              GestureDetector(
                onTap: () {
                  if (imageUrl.isNotEmpty) {
                    FullScreenImageViewer.show(
                      Get.context!,
                      imageUrl: imageUrl,
                      title: title,
                      subtitle: docName,
                    );
                  }
                },
                child: Container(
                  height: 220,
                  decoration: BoxDecoration(
                    color: const Color(0xFF040A1A),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF1B366B), width: 1.0),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        _buildDynamicImage(imageUrl, title, docName),
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.75),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: AppColors.cyanNeon.withOpacity(0.5), width: 0.8),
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
              const SizedBox(height: 10),

              // Document Filename Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF071430),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF183260), width: 1.0),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.image_outlined, size: 16, color: AppColors.goldLight),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        docName.isNotEmpty ? docName : 'Monthly_and_Weekly_Follow_Number.jpg',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: const Color(0xFFC7D7F0),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Action Buttons: Replace, Delete, Save
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 460) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: AdminButton(
                                text: '🔄 Replace Image',
                                isSecondary: true,
                                isSmall: true,
                                onPressed: () => controller.replaceFollowImage(keyName),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: AdminButton(
                                text: '🗑️ Delete Image',
                                isSecondary: true,
                                isSmall: true,
                                onPressed: () => controller.deleteFollowImage(keyName),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        AdminButton(
                          text: '💾 Save Image',
                          isSmall: true,
                          width: double.infinity,
                          onPressed: () => controller.saveFollowImage(keyName),
                        ),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(
                        child: AdminButton(
                          text: '🔄 Replace Image',
                          isSecondary: true,
                          isSmall: true,
                          onPressed: () => controller.replaceFollowImage(keyName),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AdminButton(
                          text: '🗑️ Delete Image',
                          isSecondary: true,
                          isSmall: true,
                          onPressed: () => controller.deleteFollowImage(keyName),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AdminButton(
                          text: '💾 Save Image',
                          isSmall: true,
                          onPressed: () => controller.saveFollowImage(keyName),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ] else ...[
              // Upload Dropzone
              Container(
                padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF050E24),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF1F417E),
                    width: 1.2,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF0E224D),
                        border: Border.all(color: AppColors.goldBorder, width: 1.2),
                      ),
                      child: const Icon(Icons.cloud_upload_outlined, color: AppColors.goldLight, size: 26),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Upload Image for $title',
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Select an image (JPG, PNG, WebP) from device to upload to backend',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF8CA3C7),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    AdminButton(
                      text: '📤 Upload Image',
                      isSmall: true,
                      onPressed: () => controller.uploadFollowImage(keyName),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildDynamicImage(String url, String title, String docName) {
    if (url.trim().isEmpty) return _buildPlaceholderPreview(title, docName);
    return SafeImageDisplay(
      imagePath: url,
      fit: BoxFit.contain,
      placeholderBuilder: (context) => _buildPlaceholderPreview(title, docName),
      errorBuilder: (context, error) => _buildPlaceholderPreview(title, docName),
    );
  }

  Widget _buildPlaceholderPreview(String title, String docName) {
    return Container(
      color: const Color(0xFF040A1A),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.image_outlined, size: 40, color: Color(0xFF4A6590)),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            docName.isNotEmpty ? docName : 'Preview Image',
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              color: const Color(0xFF8CA3C7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentFilterChip({
    required String id,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF142B5B) : const Color(0xFF091738),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? AppColors.cyanNeon : const Color(0xFF1E3D75),
            width: isSelected ? 1.2 : 0.8,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? AppColors.cyanNeon : const Color(0xFFC7D7F0),
          ),
        ),
      ),
    );
  }
}
