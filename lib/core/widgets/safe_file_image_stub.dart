import 'package:flutter/widgets.dart';

/// Web and non-IO platform stub for local file system image rendering.
/// Prevents the "Unsupported operation: _Namespace" crash on Flutter Web.
Widget? buildPlatformFileImage(
  String path,
  BoxFit fit,
  Widget Function(BuildContext context, Object error, StackTrace? stackTrace)? errorBuilder,
) {
  // Local file system is not accessible on web browsers
  return null;
}
