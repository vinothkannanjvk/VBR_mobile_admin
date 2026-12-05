import 'package:get/get.dart';
import '../../../data/repositories/results_repository.dart';
import '../controllers/result_proof_controller.dart';

class ResultProofBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<ResultProofController>()) {
      final args = Get.arguments;
      Future.microtask(() {
        if (Get.isRegistered<ResultProofController>()) {
          Get.find<ResultProofController>().syncFromNavigationArguments(args: args);
        }
      });
      return;
    }
    Get.lazyPut<ResultProofController>(
      () => ResultProofController(repository: Get.find<ResultsRepository>()),
    );
  }
}

