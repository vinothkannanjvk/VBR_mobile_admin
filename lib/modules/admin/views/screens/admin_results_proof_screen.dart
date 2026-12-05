import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/country_flag.dart';
import '../../../../core/widgets/fullscreen_image_viewer.dart';
import '../../../../core/widgets/safe_image_display.dart';
import '../../controllers/admin_controller.dart';
import '../../widgets/admin_common_widgets.dart';

class AdminResultsProofScreen extends StatelessWidget {
  final AdminController controller;

  const AdminResultsProofScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminCard(
            title: 'Manage Result & Proof',
            trailing: Obx(
              () => AdminStatusBadge(
                status: controller.hasProofUploaded.value ? 'Published' : 'Draft',
              ),
            ),
            child: Obx(() {
              final selectedCountry = controller.selectedResultCountry.value;
              final isMalaysia = selectedCountry == 'Malaysia';

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Field 1: Country Name Dropdown
                  Text(
                    'Country Name',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFC7D7F0),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Select country to manage its official result proof image.',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF8CA3C7),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF091738),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF1E3D75), width: 1.2),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedCountry,
                        dropdownColor: const Color(0xFF0D1E45),
                        icon: const Icon(Icons.arrow_drop_down, color: AppColors.goldLight, size: 24),
                        isExpanded: true,
                        onChanged: (String? newCountry) {
                          if (newCountry != null) {
                            controller.setResultCountry(newCountry);
                          }
                        },
                        items: controller.availableResultCountries.map<DropdownMenuItem<String>>((String country) {
                          CountryType itemType = CountryType.malaysia;
                          if (country == 'Singapore') itemType = CountryType.singapore;
                          if (country == 'India') itemType = CountryType.india;
                          return DropdownMenuItem<String>(
                            value: country,
                            child: Row(
                              children: [
                                CountryFlagBadge(country: itemType, size: 20),
                                const SizedBox(width: 12),
                                Text(
                                  country,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Malaysia: 3 Segments with Separate Image Upload Options
                  if (isMalaysia) ...[
                    // Segment Selector Chips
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
                            'Each segment has a separate official proof image upload option matching the mobile application.',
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
                                isSelected: controller.selectedResultMalaysiaSegment.value == 'all',
                                onTap: () => controller.setResultMalaysiaSegment('all'),
                              ),
                              _buildSegmentFilterChip(
                                id: 'mpt',
                                label: 'Segment 1 • MPT / Magnum / Toto',
                                isSelected: controller.selectedResultMalaysiaSegment.value == 'mpt',
                                onTap: () => controller.setResultMalaysiaSegment('mpt'),
                              ),
                              _buildSegmentFilterChip(
                                id: 'daily_draw',
                                label: 'Segment 2 • Grand Dragon / 9 Lotto',
                                isSelected: controller.selectedResultMalaysiaSegment.value == 'daily_draw',
                                onTap: () => controller.setResultMalaysiaSegment('daily_draw'),
                              ),
                              _buildSegmentFilterChip(
                                id: 'east_malaysia',
                                label: 'Segment 3 • Sabah 88 / Sarawak / Sandakan',
                                isSelected: controller.selectedResultMalaysiaSegment.value == 'east_malaysia',
                                onTap: () => controller.setResultMalaysiaSegment('east_malaysia'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Render Segments
                    ..._buildMalaysiaSegmentCards(),
                  ] else ...[
                    // Singapore or India Single Proof Image Section
                    Text(
                      'Proof Image',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFC7D7F0),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Upload, preview, replace, or delete the official winning result proof for $selectedCountry.',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF8CA3C7),
                      ),
                    ),
                    const SizedBox(height: 12),

                    _buildSegmentProofCard(
                      keyName: selectedCountry,
                      title: selectedCountry == 'Singapore' ? 'Singapore Pools' : 'India (Kerala Dear)',
                      subtitle: 'Official Winning Result Document',
                      countryType: selectedCountry == 'Singapore' ? CountryType.singapore : CountryType.india,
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

  List<Widget> _buildMalaysiaSegmentCards() {
    final activeSeg = controller.selectedResultMalaysiaSegment.value;
    final List<Widget> widgets = [];

    for (final seg in controller.malaysiaSegments) {
      final segId = seg['id']!;
      final title = seg['title']!;
      final shortLabel = seg['shortLabel']!;
      final storageKey = 'Malaysia_$segId';

      if (activeSeg != 'all' && activeSeg != segId) {
        continue;
      }

      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: _buildSegmentProofCard(
            keyName: storageKey,
            title: title,
            subtitle: shortLabel,
            countryType: CountryType.malaysia,
            segmentNumberTag: segId == 'mpt'
                ? 'Segment 1'
                : (segId == 'daily_draw' ? 'Segment 2' : 'Segment 3'),
          ),
        ),
      );
    }

    return widgets;
  }

  Widget _buildSegmentProofCard({
    required String keyName,
    required String title,
    required String subtitle,
    required CountryType countryType,
    String? segmentNumberTag,
  }) {
    return Obx(() {
      final hasProof = controller.hasProofFor(keyName);
      final proofUrl = controller.getProofUrlFor(keyName);
      final docName = controller.getProofDocNameFor(keyName);
      final isUploading = controller.isUploadingProof[keyName] ?? false;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF081534),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasProof ? AppColors.cyanNeon.withOpacity(0.5) : const Color(0xFF1B366B),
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
            // Header Bar with Segment Title and Status
            LayoutBuilder(
              builder: (context, constraints) {
                final stackHeader = constraints.maxWidth < 480;
                final statusBadge = Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: hasProof
                        ? AppColors.success.withOpacity(0.18)
                        : const Color(0xFF1E365E),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: hasProof ? AppColors.success : const Color(0xFF2E4E85),
                      width: 0.9,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        hasProof ? Icons.verified : Icons.pending_outlined,
                        size: 12,
                        color: hasProof ? AppColors.success : const Color(0xFF8CA3C7),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        hasProof ? 'Proof Attached' : 'No Proof',
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: hasProof ? AppColors.success : const Color(0xFF8CA3C7),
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

            // Upload Dropzone or Visual Preview Box
            if (isUploading)
              Container(
                height: 200,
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
                      'Uploading & Publishing proof image...',
                      style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70),
                    ),
                  ],
                ),
              )
            else if (hasProof) ...[
              // Preview Container
              GestureDetector(
                onTap: () {
                  if (proofUrl.isNotEmpty) {
                    FullScreenImageViewer.show(
                      Get.context!,
                      imageUrl: proofUrl,
                      title: title,
                      subtitle: docName,
                    );
                  }
                },
                child: Container(
                  height: 200,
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
                        _buildDynamicImage(proofUrl, title, docName),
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

              // Document Filename Tag
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF071430),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF183260), width: 1.0),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.description_outlined, size: 16, color: AppColors.goldLight),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        docName.isNotEmpty ? docName : 'Official_Results_Proof.png',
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

              // Actions: Replace, Delete, Save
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
                                text: '🔄 Replace Proof',
                                isSecondary: true,
                                isSmall: true,
                                onPressed: () => controller.replaceSegmentProof(keyName),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: AdminButton(
                                text: '🗑️ Delete Proof',
                                isSecondary: true,
                                isSmall: true,
                                onPressed: () => controller.deleteSegmentProof(keyName),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        AdminButton(
                          text: '💾 Save Proof Image',
                          isSmall: true,
                          width: double.infinity,
                          onPressed: () => controller.saveSegmentProof(keyName),
                        ),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(
                        child: AdminButton(
                          text: '🔄 Replace Proof',
                          isSecondary: true,
                          isSmall: true,
                          onPressed: () => controller.replaceSegmentProof(keyName),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AdminButton(
                          text: '🗑️ Delete Proof',
                          isSecondary: true,
                          isSmall: true,
                          onPressed: () => controller.deleteSegmentProof(keyName),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AdminButton(
                          text: '💾 Save Proof Image',
                          isSmall: true,
                          onPressed: () => controller.saveSegmentProof(keyName),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ] else ...[
              // Empty Upload Dropzone
              InkWell(
                onTap: () => controller.uploadSegmentProof(keyName),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF06122C),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF1E3D75),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.cloud_upload_outlined,
                        size: 38,
                        color: AppColors.cyanNeon,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Upload Result Proof for $title',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap to attach official winning proof (JPG, PNG, WebP up to 10MB)',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          color: const Color(0xFF8CA3C7),
                        ),
                      ),
                      const SizedBox(height: 12),
                      AdminButton(
                        text: '📤 Upload Proof Image',
                        isSmall: true,
                        onPressed: () => controller.uploadSegmentProof(keyName),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AdminButton(
                    text: '💾 Save Proof Image',
                    isSmall: true,
                    onPressed: () => controller.saveSegmentProof(keyName),
                  ),
                ],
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

  Widget _buildSegmentFilterChip({
    required String id,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF13326B) : const Color(0xFF091738),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.goldLight : const Color(0xFF1D3B73),
            width: isSelected ? 1.5 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.goldPrimary.withOpacity(0.2),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 13,
              color: isSelected ? AppColors.goldPrimary : const Color(0xFF5A75A0),
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : const Color(0xFF8CA3C7),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderPreview(String title, String docName) {
    return Container(
      color: const Color(0xFF07132D),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.verified_outlined,
            size: 42,
            color: AppColors.goldLight,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            docName.isNotEmpty ? docName : 'Official Winning Result Document',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              color: const Color(0xFF8CA3C7),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
