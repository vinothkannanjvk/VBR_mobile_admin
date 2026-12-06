import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../constants/api_constants.dart';
import 'safe_image_display.dart';

class FullScreenImageViewer extends StatefulWidget {
  final String imageUrl;
  final List<String>? imageUrls;
  final int initialIndex;
  final String title;
  final String? subtitle;

  const FullScreenImageViewer({
    super.key,
    required this.imageUrl,
    this.imageUrls,
    this.initialIndex = 0,
    this.title = 'Image Preview',
    this.subtitle,
  });

  static Future<void> show(
    BuildContext context, {
    required String imageUrl,
    List<String>? imageUrls,
    int initialIndex = 0,
    String title = 'Image Preview',
    String? subtitle,
  }) {
    return Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: true,
        pageBuilder: (context, animation, secondaryAnimation) => FullScreenImageViewer(
          imageUrl: imageUrl,
          imageUrls: imageUrls,
          initialIndex: initialIndex,
          title: title,
          subtitle: subtitle,
        ),
      ),
    );
  }

  @override
  State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
  late final List<String> _images;
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    final provided = widget.imageUrls?.where((e) => e.trim().isNotEmpty).toList() ?? const [];
    _images = provided.isNotEmpty
        ? provided
        : (widget.imageUrl.trim().isNotEmpty ? [widget.imageUrl.trim()] : const ['']);
    _currentIndex = widget.initialIndex.clamp(0, _images.length - 1);
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasMultiple = _images.length > 1;

    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.95),
      body: SafeArea(
        child: Column(
          children: [
            // Header Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF071430).withOpacity(0.9),
                border: const Border(
                  bottom: BorderSide(color: Color(0xFF1E3A70), width: 1.0),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.goldLight, size: 18),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (widget.subtitle != null && widget.subtitle!.isNotEmpty)
                          Text(
                            widget.subtitle!,
                            style: GoogleFonts.poppins(
                              fontSize: 10.5,
                              color: const Color(0xFF8CA3C7),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  if (hasMultiple) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF132B5C),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.goldLight.withOpacity(0.6), width: 1.0),
                      ),
                      child: Text(
                        '${_currentIndex + 1} / ${_images.length}',
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.goldLight,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF132B5C),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.cyanNeon.withOpacity(0.6), width: 1.0),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.zoom_in, size: 13, color: AppColors.cyanNeon),
                        const SizedBox(width: 3),
                        Text(
                          'Pinch to Zoom',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.cyanNeon,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 22),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),

            // Swipeable & Zoomable Interactive Viewer
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _images.length,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                },
                itemBuilder: (context, index) {
                  final resolved = ApiConstants.resolveImageUrl(_images[index]);
                  return Center(
                    child: InteractiveViewer(
                      panEnabled: true,
                      boundaryMargin: const EdgeInsets.all(40),
                      minScale: 0.5,
                      maxScale: 4.5,
                      child: _buildImage(resolved),
                    ),
                  );
                },
              ),
            ),

            // Bottom Footer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              color: const Color(0xFF071430).withOpacity(0.8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasMultiple) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_images.length, (i) {
                        final active = i == _currentIndex;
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
                    ),
                    const SizedBox(height: 6),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.touch_app_outlined, size: 14, color: AppColors.goldLight),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          hasMultiple
                              ? 'Swipe left or right to browse • Pinch to zoom'
                              : 'Double-tap or pinch to inspect authentic details',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: const Color(0xFF8CA3C7),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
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
