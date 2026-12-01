import 'package:get/get.dart';
import '../../../data/repositories/results_repository.dart';
import '../controllers/result_proof_controller.dart';

class ResultProofBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ResultProofController>(
      () => ResultProofController(repository: Get.find<ResultsRepository>()),
    );
  }
}

