import 'package:get/get.dart';
import '../../../core/services/admin_api_service.dart';
import '../../../data/repositories/admin_repository.dart';
import '../../../data/repositories/prediction_repository.dart';
import '../../../data/repositories/results_repository.dart';
import '../controllers/admin_controller.dart';

class AdminBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<IAdminApiService>()) {
      Get.lazyPut<IAdminApiService>(() => AdminApiService(), fenix: true);
    }
    if (!Get.isRegistered<IAdminRepository>()) {
      Get.lazyPut<IAdminRepository>(
        () => AdminRepository(apiService: Get.find<IAdminApiService>()),
        fenix: true,
      );
    }
    Get.lazyPut<AdminController>(
      () => AdminController(
        repository: Get.find<IAdminRepository>(),
        predictionRepository: Get.isRegistered<PredictionRepository>() ? Get.find<PredictionRepository>() : null,
        resultsRepository: Get.isRegistered<ResultsRepository>() ? Get.find<ResultsRepository>() : null,
      ),
    );
  }
}
