import 'dart:io';
import 'package:flutter/foundation.dart';

/// Native mobile and desktop platform implementation for environment detection.
bool isFlutterTestEnvironment() {
  if (kIsWeb) return false;
  try {
    return Platform.environment.containsKey('FLUTTER_TEST');
  } catch (_) {
    return false;
  }
}
