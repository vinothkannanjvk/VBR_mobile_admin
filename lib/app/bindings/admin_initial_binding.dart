import 'package:get/get.dart';
import '../../core/services/admin_api_service.dart';
import '../../core/services/admin_session_service.dart';
import '../../data/repositories/admin_repository.dart';
import '../../modules/admin/controllers/admin_controller.dart';

class AdminInitialBinding extends Bindings {
  @override
  void dependencies() {
    // Admin Services
    Get.lazyPut<IAdminApiService>(() => AdminApiService(), fenix: true);
    Get.lazyPut<AdminSessionService>(() => AdminSessionService(), fenix: true);

    // Admin Repository
    Get.lazyPut<IAdminRepository>(
      () => AdminRepository(apiService: Get.find<IAdminApiService>()),
      fenix: true,
    );
    Get.lazyPut<AdminRepository>(
      () => AdminRepository(apiService: Get.find<IAdminApiService>()),
      fenix: true,
    );

    // Admin Master Controller
    Get.lazyPut<AdminController>(
      () => AdminController(repository: Get.find<IAdminRepository>()),
      fenix: true,
    );
  }
}
