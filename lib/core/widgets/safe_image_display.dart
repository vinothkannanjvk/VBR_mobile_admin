import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../constants/api_constants.dart';
import 'safe_file_image_stub.dart'
    if (dart.library.io) 'safe_file_image_io.dart';

/// A cross-platform image display widget that safely handles:
/// - Network images (HTTP, HTTPS, Blob URLs)
/// - Asset images (bundled in the app)
/// - Local device file images (Native platforms ONLY - completely safe on Flutter Web)
///
/// Prevents the "Unsupported operation: _Namespace" crash on Flutter Web.
class SafeImageDisplay extends StatelessWidget {
  final String imagePath;
  final BoxFit fit;
  final Widget Function(BuildContext context)? placeholderBuilder;
  final Widget Function(BuildContext context, Object error)? errorBuilder;
  final bool showLoadingIndicator;

  const SafeImageDisplay({
    super.key,
    required this.imagePath,
    this.fit = BoxFit.contain,
    this.placeholderBuilder,
    this.errorBuilder,
    this.showLoadingIndicator = true,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = imagePath.trim();
    if (trimmed.isEmpty) {
      return placeholderBuilder?.call(context) ?? _defaultPlaceholder(context);
    }

    final resolved = ApiConstants.resolveImageUrl(trimmed);

    // 1. Network / Blob / Relative Uploaded Asset Image
    if (resolved.startsWith('http://') ||
        resolved.startsWith('https://') ||
        resolved.startsWith('blob:') ||
        resolved.startsWith('/uploads/')) {
      return Image.network(
        resolved,
        fit: fit,
        loadingBuilder: (context, child, progress) {
          if (progress == null || !showLoadingIndicator) return child;
          final total = progress.expectedTotalBytes;
          final loaded = progress.cumulativeBytesLoaded;
          return Center(
            child: CircularProgressIndicator(
              value: total != null && total > 0 ? loaded / total : null,
              color: AppColors.goldLight,
              strokeWidth: 2,
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return errorBuilder?.call(context, error) ??
              placeholderBuilder?.call(context) ??
              _defaultPlaceholder(context);
        },
      );
    }

    // 2. Explicit Asset Image
    if (resolved.startsWith('assets/')) {
      return Image.asset(
        resolved,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return errorBuilder?.call(context, error) ??
              placeholderBuilder?.call(context) ??
              _defaultPlaceholder(context);
        },
      );
    }

    // 3. Local File System Image (Native Mobile/Desktop ONLY - never invoked on Web)
    if (!kIsWeb) {
      final fileWidget = buildPlatformFileImage(
        resolved,
        fit,
        (context, error, stackTrace) =>
            errorBuilder?.call(context, error) ??
            placeholderBuilder?.call(context) ??
            _defaultPlaceholder(context),
      );
      if (fileWidget != null) {
        return fileWidget;
      }
    }

    // 4. Default Asset Image fallback
    final assetPath = resolved.startsWith('assets/')
        ? resolved
        : 'assets/images/$resolved';
    return Image.asset(
      assetPath,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return errorBuilder?.call(context, error) ??
            placeholderBuilder?.call(context) ??
            _defaultPlaceholder(context);
      },
    );
  }

  Widget _defaultPlaceholder(BuildContext context) {
    return Container(
      color: const Color(0xFF040A1A),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.image_outlined, size: 36, color: Color(0xFF4A6590)),
          const SizedBox(height: 6),
          Text(
            'No Image',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: const Color(0xFF8A9BAE),
            ),
          ),
        ],
      ),
    );
  }
}
