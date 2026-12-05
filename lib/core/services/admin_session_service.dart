import 'package:get/get.dart';
import 'session_storage.dart';

class AdminSessionService extends GetxService {
  final ISessionStorage storage;

  AdminSessionService({ISessionStorage? storage})
      : storage = storage ?? SessionStorageFactory.create();

  final RxBool isAdminLoggedIn = false.obs;
  final RxString adminName = 'Admin'.obs;
  final RxString adminEmail = 'admin@vbr.com'.obs;
  final RxString adminRole = 'Super Admin'.obs;
  final RxnString accessToken = RxnString();
  final RxnString refreshToken = RxnString();

  Future<bool>? _restoreFuture;

  @override
  void onInit() {
    super.onInit();
    restoreAdminSession();
  }

  Future<bool> _performRestore() async {
    try {
      final token = await storage.read('admin_access_token');
      final loggedIn = await storage.read('admin_is_logged_in');
      if (token != null && token.isNotEmpty) {
        accessToken.value = token;
      }
      final ref = await storage.read('admin_refresh_token');
      if (ref != null && ref.isNotEmpty) {
        refreshToken.value = ref;
      }
      final name = await storage.read('admin_name');
      if (name != null && name.isNotEmpty) adminName.value = name;
      final email = await storage.read('admin_email');
      if (email != null && email.isNotEmpty) adminEmail.value = email;
      final role = await storage.read('admin_role');
      if (role != null && role.isNotEmpty) adminRole.value = role;
      if (loggedIn == 'true' && token != null && token.isNotEmpty) {
        isAdminLoggedIn.value = true;
      }
      return isAdminLoggedIn.value;
    } catch (_) {
      return false;
    } finally {
      _restoreFuture = null;
    }
  }

  void saveAdminSession({
    required String name,
    required String email,
    String role = 'Super Admin',
    String? token,
    String? refreshToken,
  }) {
    isAdminLoggedIn.value = true;
    adminName.value = name;
    adminEmail.value = email;
    adminRole.value = role;
    if (token != null && token.isNotEmpty) {
      accessToken.value = token;
    }
    if (refreshToken != null && refreshToken.isNotEmpty) {
      this.refreshToken.value = refreshToken;
    }
    _persistAdminSession();
  }

  Future<void> _persistAdminSession() async {
    try {
      await storage.write('admin_is_logged_in', isAdminLoggedIn.value ? 'true' : 'false');
      await storage.write('admin_name', adminName.value);
      await storage.write('admin_email', adminEmail.value);
      await storage.write('admin_role', adminRole.value);
      if (accessToken.value != null && accessToken.value!.isNotEmpty) {
        await storage.write('admin_access_token', accessToken.value!);
      }
      if (refreshToken.value != null && refreshToken.value!.isNotEmpty) {
        await storage.write('admin_refresh_token', refreshToken.value!);
      }
    } catch (_) {}
  }

  Future<bool> restoreAdminSession() {
    if (isAdminLoggedIn.value && accessToken.value != null && accessToken.value!.isNotEmpty) {
      return Future.value(true);
    }
    return _restoreFuture ??= _performRestore();
  }

  void clearAdminSession() {
    isAdminLoggedIn.value = false;
    adminName.value = 'Admin';
    adminEmail.value = 'admin@vbr.com';
    adminRole.value = 'Super Admin';
    accessToken.value = null;
    refreshToken.value = null;
    try {
      storage.delete('admin_is_logged_in');
      storage.delete('admin_name');
      storage.delete('admin_email');
      storage.delete('admin_role');
      storage.delete('admin_access_token');
      storage.delete('admin_refresh_token');
    } catch (_) {}
  }
}
