import 'package:get/get.dart';
import '../../core/services/ad_service.dart';
import '../../core/services/api_service.dart';
import '../../core/services/admin_api_service.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/session_service.dart';
import '../../data/providers/app_provider.dart';
import '../../data/providers/prediction_provider.dart';
import '../../data/providers/results_provider.dart';
import '../../data/repositories/app_repository.dart';
import '../../data/repositories/admin_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/prediction_repository.dart';
import '../../data/repositories/results_repository.dart';
import '../../modules/side_menu/controllers/side_menu_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Services
    if (!Get.isRegistered<IApiService>()) {
      Get.put<IApiService>(ApiService(), permanent: true);
    }
    if (!Get.isRegistered<IAdminApiService>()) {
      Get.lazyPut<IAdminApiService>(() => AdminApiService(), fenix: true);
    }
    if (!Get.isRegistered<SessionService>()) {
      Get.put<SessionService>(SessionService(), permanent: true);
    }
    Get.put<AdService>(AdService(), permanent: true);
    Get.lazyPut<IAdService>(() => Get.find<AdService>(), fenix: true);

    // Providers
    Get.lazyPut<PredictionProvider>(() => PredictionProvider(apiService: Get.find<IApiService>()), fenix: true);
    Get.lazyPut<ResultsProvider>(() => ResultsProvider(apiService: Get.find<IApiService>()), fenix: true);
    Get.lazyPut<AppProvider>(() => AppProvider(apiService: Get.find<IApiService>()), fenix: true);

    // Repositories
    Get.lazyPut<PredictionRepository>(() => PredictionRepository(provider: Get.find<PredictionProvider>()), fenix: true);
    Get.lazyPut<ResultsRepository>(() => ResultsRepository(provider: Get.find<ResultsProvider>()), fenix: true);
    Get.lazyPut<AppRepository>(() => AppRepository(provider: Get.find<AppProvider>()), fenix: true);
    Get.lazyPut<IAdminRepository>(() => AdminRepository(apiService: Get.find<IAdminApiService>()), fenix: true);
    Get.lazyPut<AdminRepository>(() => AdminRepository(apiService: Get.find<IAdminApiService>()), fenix: true);
    Get.lazyPut<IAuthRepository>(() => AuthRepository(apiService: Get.find<IApiService>()), fenix: true);
    Get.lazyPut<AuthRepository>(() => AuthRepository(apiService: Get.find<IApiService>()), fenix: true);

    // Auth Service
    Get.lazyPut<AuthService>(
      () => AuthService(
        repository: Get.find<IAuthRepository>(),
        sessionService: Get.find<SessionService>(),
      ),
      fenix: true,
    );

    // Controllers
    Get.lazyPut<SideMenuController>(
      () => SideMenuController(repository: Get.find<AppRepository>()),
      fenix: true,
    );
  }
}
