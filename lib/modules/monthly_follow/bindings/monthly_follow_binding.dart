import 'package:get/get.dart';
import '../../../data/providers/results_provider.dart';
import '../../../data/repositories/results_repository.dart';
import '../controllers/monthly_follow_controller.dart';

class MonthlyFollowBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ResultsRepository>()) {
      Get.lazyPut<ResultsRepository>(() => ResultsRepository(provider: ResultsProvider()));
    }
    if (Get.isRegistered<MonthlyFollowController>()) {
      final args = Get.arguments;
      Future.microtask(() {
        if (Get.isRegistered<MonthlyFollowController>()) {
          Get.find<MonthlyFollowController>().syncFromNavigationArguments(args: args);
        }
      });
      return;
    }
    Get.lazyPut<MonthlyFollowController>(
      () => MonthlyFollowController(repository: Get.find<ResultsRepository>()),
    );
  }
}

