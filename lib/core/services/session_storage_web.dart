import 'dart:js_interop';
import 'session_storage_interface.dart';

@JS('window.localStorage.setItem')
external void _localStorageSetItem(String key, String value);

@JS('window.localStorage.getItem')
external String? _localStorageGetItem(String key);

@JS('window.localStorage.removeItem')
external void _localStorageRemoveItem(String key);

/// Web implementation using browser `localStorage` with an in-memory fallback
/// so admin auth sessions survive page reloads and SPA navigation.
class WebSessionStorage implements ISessionStorage {
  static const String _prefix = 'vbr_';
  final Map<String, String> _memoryFallback = {};

  @override
  Future<void> write(String key, String value) async {
    _memoryFallback[key] = value;
    try {
      _localStorageSetItem('$_prefix$key', value);
    } catch (_) {}
  }

  @override
  Future<String?> read(String key) async {
    try {
      final val = _localStorageGetItem('$_prefix$key');
      if (val != null) {
        _memoryFallback[key] = val;
        return val;
      }
    } catch (_) {}
    return _memoryFallback[key];
  }

  @override
  Future<void> delete(String key) async {
    _memoryFallback.remove(key);
    try {
      _localStorageRemoveItem('$_prefix$key');
    } catch (_) {}
  }

  @override
  Future<void> clear() async {
    final keys = List<String>.from(_memoryFallback.keys);
    _memoryFallback.clear();
    for (final k in keys) {
      try {
        _localStorageRemoveItem('$_prefix$k');
      } catch (_) {}
    }
  }
}

ISessionStorage createPlatformSessionStorage({String? customPath}) {
  return WebSessionStorage();
}
