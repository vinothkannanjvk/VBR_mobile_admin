import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Native mobile and desktop platform implementation for local file images.
Widget? buildPlatformFileImage(
  String path,
  BoxFit fit,
  Widget Function(BuildContext context, Object error, StackTrace? stackTrace)? errorBuilder,
) {
  // Never attempt file system operations on Flutter Web (prevents _Namespace crash)
  if (kIsWeb) return null;

  try {
    final file = File(path);
    if (file.existsSync()) {
      return Image.file(
        file,
        fit: fit,
        errorBuilder: errorBuilder,
      );
    }
  } catch (_) {}
  return null;
}
