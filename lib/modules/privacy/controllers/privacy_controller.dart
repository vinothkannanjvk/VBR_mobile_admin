import 'package:get/get.dart';
import '../../../data/repositories/app_repository.dart';

class PrivacyController extends GetxController {
  final AppRepository repository;

  PrivacyController({required this.repository});

  final RxList<String> policies = <String>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    final initial = repository.getPrivacyPolicies();
    if (initial.isNotEmpty) {
      policies.assignAll(initial);
    }
    loadPrivacy();
  }

  @override
  void onReady() {
    super.onReady();
    if (!Get.testMode) {
      loadPrivacy();
    }
  }

  Future<void> loadPrivacy() async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final live = await repository.fetchPrivacyPolicies();
      policies.assignAll(live);
    } catch (_) {
      errorMessage.value = 'Unable to fetch the latest Privacy Policy.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshPrivacy() async {
    await loadPrivacy();
  }
}
