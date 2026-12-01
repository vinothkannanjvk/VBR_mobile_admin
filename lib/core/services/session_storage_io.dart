import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'platform_env_stub.dart'
    if (dart.library.io) 'platform_env_io.dart';
import 'session_storage_interface.dart';

class FileSessionStorage implements ISessionStorage {
  final String? customFilePath;
  final Map<String, String> _cache = {};
  bool _isLoaded = false;

  FileSessionStorage({this.customFilePath});

  File? _getFile() {
    if (kIsWeb) return null;
    try {
      if (customFilePath != null && customFilePath!.isNotEmpty) {
        return File(customFilePath!);
      }
      final dir = Directory.systemTemp.path;
      return File('$dir/vbr_session_secure.json');
    } catch (_) {
      return null;
    }
  }

  Future<void> _ensureLoaded() async {
    if (_isLoaded) return;
    _isLoaded = true;
    final file = _getFile();
    if (file != null && await file.exists()) {
      try {
        final content = await file.readAsString();
        if (content.isNotEmpty) {
          final decoded = jsonDecode(content);
          if (decoded is Map) {
            decoded.forEach((key, value) {
              if (value != null) {
                _cache[key.toString()] = value.toString();
              }
            });
          }
        }
      } catch (_) {}
    }
  }

  Future<void> _persist() async {
    final file = _getFile();
    if (file != null) {
      try {
        await file.writeAsString(jsonEncode(_cache), flush: true);
      } catch (_) {}
    }
  }

  @override
  Future<void> write(String key, String value) async {
    await _ensureLoaded();
    _cache[key] = value;
    await _persist();
  }

  @override
  Future<String?> read(String key) async {
    await _ensureLoaded();
    return _cache[key];
  }

  @override
  Future<void> delete(String key) async {
    await _ensureLoaded();
    _cache.remove(key);
    await _persist();
  }

  @override
  Future<void> clear() async {
    _cache.clear();
    final file = _getFile();
    if (file != null && await file.exists()) {
      try {
        await file.delete();
      } catch (_) {}
    }
  }
}

/// Native mobile and desktop platform implementation for session storage.
ISessionStorage createPlatformSessionStorage({String? customPath}) {
  if (kIsWeb || isFlutterTestEnvironment()) {
    return MemorySessionStorage();
  }
  return FileSessionStorage(customFilePath: customPath);
}
