import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../constants/api_constants.dart';
import 'safe_image_display.dart';

class FullScreenImageViewer extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String? subtitle;

  const FullScreenImageViewer({
    super.key,
    required this.imageUrl,
    this.title = 'Image Preview',
    this.subtitle,
  });

  static Future<void> show(
    BuildContext context, {
    required String imageUrl,
    String title = 'Image Preview',
    String? subtitle,
  }) {
    return Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: true,
        pageBuilder: (context, animation, secondaryAnimation) => FullScreenImageViewer(
          imageUrl: imageUrl,
          title: title,
          subtitle: subtitle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolved = ApiConstants.resolveImageUrl(imageUrl);

    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.95),
      body: SafeArea(
        child: Column(
          children: [
            // Header Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF071430).withOpacity(0.9),
                border: const Border(
                  bottom: BorderSide(color: Color(0xFF1E3A70), width: 1.0),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.goldLight, size: 20),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitle != null && subtitle!.isNotEmpty)
                          Text(
                            subtitle!,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: const Color(0xFF8CA3C7),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF132B5C),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.cyanNeon.withOpacity(0.6), width: 1.0),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.zoom_in, size: 14, color: AppColors.cyanNeon),
                        const SizedBox(width: 4),
                        Text(
                          'Pinch to Zoom',
                          style: GoogleFonts.poppins(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.cyanNeon,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 24),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),

            // Zoomable Interactive Viewer
            Expanded(
              child: Center(
                child: InteractiveViewer(
                  panEnabled: true,
                  boundaryMargin: const EdgeInsets.all(40),
                  minScale: 0.5,
                  maxScale: 4.5,
                  child: _buildImage(resolved),
                ),
              ),
            ),

            // Bottom Footer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              color: const Color(0xFF071430).withOpacity(0.8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.touch_app_outlined, size: 14, color: AppColors.goldLight),
                  const SizedBox(width: 6),
                  Text(
                    'Double-tap or pinch to inspect authentic details',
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
    );
  }

  Widget _buildImage(String path) {
    if (path.isEmpty) {
      return _buildErrorState('No image source provided');
    }

    return SafeImageDisplay(
      imagePath: path,
      fit: BoxFit.contain,
      showLoadingIndicator: true,
      errorBuilder: (context, error) => _buildErrorState('Failed to load image'),
      placeholderBuilder: (context) => _buildErrorState('No image source provided'),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.broken_image_outlined, size: 60, color: Color(0xFFEF5350)),
          const SizedBox(height: 12),
          Text(
            message,
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
