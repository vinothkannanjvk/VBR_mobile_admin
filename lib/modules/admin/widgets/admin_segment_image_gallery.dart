import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/fullscreen_image_viewer.dart';
import '../../../core/widgets/safe_image_display.dart';
import 'admin_common_widgets.dart';

/// Responsive multi-image gallery for Admin segment upload cards.
/// Supports multi-image selection (7+ images), individual replace/delete, and full-screen swipe preview.
class AdminSegmentImageGallery extends StatelessWidget {
  final String title;
  final String defaultDocName;
  final List<String> imageUrls;
  final List<String> docNames;
  final bool isUploading;
  final String uploadingLabel;
  final String emptyTitle;
  final String emptySubtitle;
  final String uploadButtonText;
  final String replaceButtonText;
  final String deleteButtonText;
  final String saveButtonText;
  final VoidCallback onAddImages;
  final void Function(int index) onReplaceAt;
  final void Function(int index) onDeleteAt;
  final VoidCallback onDeleteAll;
  final VoidCallback onSave;

  const AdminSegmentImageGallery({
    super.key,
    required this.title,
    required this.defaultDocName,
    required this.imageUrls,
    required this.docNames,
    required this.isUploading,
    required this.uploadingLabel,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.uploadButtonText,
    required this.replaceButtonText,
    required this.deleteButtonText,
    required this.saveButtonText,
    required this.onAddImages,
    required this.onReplaceAt,
    required this.onDeleteAt,
    required this.onDeleteAll,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    if (isUploading) {
      return Container(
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
              uploadingLabel,
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
      );
    }

    if (imageUrls.isEmpty) {
      return InkWell(
        onTap: onAddImages,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF050E24),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF1F417E), width: 1.2),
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
                emptyTitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                emptySubtitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: const Color(0xFF8CA3C7),
                ),
              ),
              const SizedBox(height: 14),
              AdminButton(
                text: uploadButtonText,
                isSmall: true,
                onPressed: onAddImages,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Gallery summary & bulk action bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF071430),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF183260), width: 1.0),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.collections_outlined, size: 16, color: AppColors.cyanNeon),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '${imageUrls.length} ${imageUrls.length == 1 ? 'Image' : 'Images'} Uploaded (7+ supported)',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.goldLight,
                      ),
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  IntrinsicWidth(
                    child: AdminButton(
                      text: '➕ Add Images',
                      isSecondary: true,
                      isSmall: true,
                      onPressed: onAddImages,
                    ),
                  ),
                  IntrinsicWidth(
                    child: AdminButton(
                      text: '🗑️ Clear All',
                      isSecondary: true,
                      isSmall: true,
                      onPressed: onDeleteAll,
                    ),
                  ),
                  IntrinsicWidth(
                    child: AdminButton(
                      text: saveButtonText,
                      isSmall: true,
                      onPressed: onSave,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Responsive preview grid showing all uploaded images
        LayoutBuilder(
          builder: (context, constraints) {
            final maxW = constraints.maxWidth;
            final columns = maxW >= 900 ? 3 : (maxW >= 540 ? 2 : 1);
            const spacing = 10.0;
            final tileW = (maxW - spacing * (columns - 1)) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: List.generate(imageUrls.length, (idx) {
                final url = imageUrls[idx];
                final docName = idx < docNames.length && docNames[idx].trim().isNotEmpty
                    ? docNames[idx]
                    : defaultDocName;

                return SizedBox(
                  width: tileW,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF06112B),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF1B366B), width: 1.0),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF132B5C),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: AppColors.cyanNeon.withOpacity(0.6)),
                              ),
                              child: Text(
                                '#${idx + 1}',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.cyanNeon,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                docName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: const Color(0xFFC7D7F0),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () {
                            final ctx = Get.context ?? context;
                            FullScreenImageViewer.show(
                              ctx,
                              imageUrl: url,
                              imageUrls: imageUrls,
                              initialIndex: idx,
                              title: title,
                              subtitle: docName,
                            );
                          },
                          child: Container(
                            height: 170,
                            decoration: BoxDecoration(
                              color: const Color(0xFF040A1A),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFF1E3D75), width: 1.0),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SafeImageDisplay(
                                    imagePath: url,
                                    fit: BoxFit.contain,
                                    placeholderBuilder: (_) => _buildPlaceholder(docName),
                                    errorBuilder: (_, _) => _buildPlaceholder(docName),
                                  ),
                                  Positioned(
                                    bottom: 6,
                                    right: 6,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.75),
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(color: AppColors.cyanNeon.withOpacity(0.5), width: 0.8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.zoom_in, size: 11, color: AppColors.cyanNeon),
                                          const SizedBox(width: 3),
                                          Text(
                                            'Tap to Zoom',
                                            style: GoogleFonts.poppins(
                                              fontSize: 9.5,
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
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: AdminButton(
                                text: replaceButtonText,
                                isSecondary: true,
                                isSmall: true,
                                onPressed: () => onReplaceAt(idx),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: AdminButton(
                                text: deleteButtonText,
                                isSecondary: true,
                                isSmall: true,
                                onPressed: () => onDeleteAt(idx),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPlaceholder(String docName) {
    return Container(
      color: const Color(0xFF040A1A),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.image_outlined, size: 32, color: Color(0xFF4A6590)),
          const SizedBox(height: 6),
          Text(
            docName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 10.5, color: const Color(0xFF8CA3C7)),
          ),
        ],
      ),
    );
  }
}
