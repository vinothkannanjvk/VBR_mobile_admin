import 'session_storage_interface.dart';
import 'session_storage_stub.dart'
    if (dart.library.js_interop) 'session_storage_web.dart'
    if (dart.library.io) 'session_storage_io.dart';

export 'session_storage_interface.dart';

class SessionStorageFactory {
  static ISessionStorage create({bool forceMemory = false, String? customPath}) {
    if (forceMemory) {
      return MemorySessionStorage();
    }
    return createPlatformSessionStorage(customPath: customPath);
  }
}
