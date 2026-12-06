import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/country_flag.dart';
import '../../controllers/admin_controller.dart';
import '../../widgets/admin_common_widgets.dart';
import '../../widgets/admin_segment_image_gallery.dart';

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
      final proofUrls = controller.getProofUrlsFor(keyName);
      final docNames = controller.getProofDocNamesFor(keyName);
      final hasProof = proofUrls.isNotEmpty;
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
                        hasProof ? '${proofUrls.length} Proof${proofUrls.length == 1 ? '' : 's'}' : 'No Proof',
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

            // Multi-image Proof Gallery (supports 7+ images)
            AdminSegmentImageGallery(
              title: title,
              defaultDocName: 'Official_Results_Proof.png',
              imageUrls: proofUrls,
              docNames: docNames,
              isUploading: isUploading,
              uploadingLabel: 'Uploading & Publishing proof images...',
              emptyTitle: 'Upload Result Proof for $title',
              emptySubtitle: 'Tap to attach multiple winning proof images (7+ supported — JPG, PNG, WebP)',
              uploadButtonText: '📤 Upload Proof Image',
              replaceButtonText: '🔄 Replace Proof',
              deleteButtonText: '🗑️ Delete Proof',
              saveButtonText: '💾 Save Proof Image',
              onAddImages: () => controller.addSegmentProofImages(keyName),
              onReplaceAt: (idx) => controller.replaceSegmentProofAt(keyName, idx),
              onDeleteAt: (idx) => controller.deleteSegmentProofAt(keyName, idx),
              onDeleteAll: () => controller.deleteSegmentProof(keyName),
              onSave: () => controller.saveSegmentProof(keyName),
            ),
          ],
        ),
      );
    });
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

}
