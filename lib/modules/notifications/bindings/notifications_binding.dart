import 'package:get/get.dart';
import '../../../data/repositories/app_repository.dart';
import '../controllers/notifications_controller.dart';

class NotificationsBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<NotificationsController>()) {
      Future.microtask(() {
        if (Get.isRegistered<NotificationsController>()) {
          Get.find<NotificationsController>().refreshNotifications();
        }
      });
      return;
    }
    Get.lazyPut<NotificationsController>(
      () => NotificationsController(repository: Get.find<AppRepository>()),
    );
  }
}

