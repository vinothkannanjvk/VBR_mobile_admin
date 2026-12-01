import 'session_storage_interface.dart';

/// Web and non-IO platform stub for session storage.
/// Completely avoids importing `dart:io` to prevent "Unsupported operation: _Namespace" crashes on Flutter Web.
ISessionStorage createPlatformSessionStorage({String? customPath}) {
  return MemorySessionStorage();
}
