import 'package:get/get.dart';
import '../../../data/repositories/results_repository.dart';
import '../controllers/results_history_controller.dart';

class ResultsHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ResultsHistoryController>(
      () => ResultsHistoryController(repository: Get.find<ResultsRepository>()),
    );
  }
}

