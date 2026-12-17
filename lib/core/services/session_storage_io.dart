import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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

/// Native mobile storage backed by Android SharedPreferences / iOS UserDefaults
/// via MethodChannel so sessions survive app kills and OS cache evictions,
/// with automatic fallback to [FileSessionStorage] if the channel is unavailable.
class NativeMethodChannelSessionStorage implements ISessionStorage {
  static const MethodChannel _channel = MethodChannel('com.vbr.app/session_storage');
  final FileSessionStorage _fallback;
  final Map<String, String> _cache = {};

  NativeMethodChannelSessionStorage({String? customFilePath})
      : _fallback = FileSessionStorage(customFilePath: customFilePath);

  @override
  Future<void> write(String key, String value) async {
    _cache[key] = value;
    try {
      await _channel.invokeMethod('write', {'key': key, 'value': value});
    } on MissingPluginException {
      await _fallback.write(key, value);
    } on PlatformException {
      await _fallback.write(key, value);
    } catch (_) {
      await _fallback.write(key, value);
    }
  }

  @override
  Future<String?> read(String key) async {
    if (_cache.containsKey(key)) return _cache[key];
    try {
      final result = await _channel.invokeMethod<String>('read', {'key': key});
      if (result != null) {
        _cache[key] = result;
        return result;
      }
      return null;
    } on MissingPluginException {
      return await _fallback.read(key);
    } on PlatformException {
      return await _fallback.read(key);
    } catch (_) {
      return await _fallback.read(key);
    }
  }

  @override
  Future<void> delete(String key) async {
    _cache.remove(key);
    try {
      await _channel.invokeMethod('delete', {'key': key});
    } on MissingPluginException {
      await _fallback.delete(key);
    } on PlatformException {
      await _fallback.delete(key);
    } catch (_) {
      await _fallback.delete(key);
    }
  }

  @override
  Future<void> clear() async {
    _cache.clear();
    await _fallback.clear();
    try {
      await _channel.invokeMethod('clear');
    } on MissingPluginException {
      // Fallback already cleared above.
    } on PlatformException {
      // Fallback already cleared above.
    } catch (_) {}
  }
}

/// Native mobile and desktop platform implementation for session storage.
ISessionStorage createPlatformSessionStorage({String? customPath}) {
  if (kIsWeb || isFlutterTestEnvironment()) {
    return MemorySessionStorage();
  }
  if (customPath != null && customPath.isNotEmpty) {
    return FileSessionStorage(customFilePath: customPath);
  }
  if (Platform.isAndroid || Platform.isIOS) {
    return NativeMethodChannelSessionStorage();
  }
  return FileSessionStorage();
}
