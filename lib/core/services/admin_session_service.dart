import 'package:get/get.dart';

class AdminSessionService extends GetxService {
  final RxBool isAdminLoggedIn = false.obs;
  final RxString adminName = 'Admin'.obs;
  final RxString adminEmail = 'admin@vbr.com'.obs;
  final RxString adminRole = 'Super Admin'.obs;

  void saveAdminSession({
    required String name,
    required String email,
    String role = 'Super Admin',
  }) {
    isAdminLoggedIn.value = true;
    adminName.value = name;
    adminEmail.value = email;
    adminRole.value = role;
  }

  void clearAdminSession() {
    isAdminLoggedIn.value = false;
    adminName.value = 'Admin';
    adminEmail.value = 'admin@vbr.com';
    adminRole.value = 'Super Admin';
  }
}
