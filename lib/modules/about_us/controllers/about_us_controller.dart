import 'package:get/get.dart';
import '../../../data/repositories/app_repository.dart';

class AboutUsController extends GetxController {
  final AppRepository repository;

  AboutUsController({required this.repository});

  final RxString aboutText = ''.obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    if (aboutText.value.isEmpty) {
      aboutText.value = repository.getAboutUs();
      loadAboutUs();
    }
  }

  @override
  void onReady() {
    super.onReady();
    if (!Get.testMode) {
      loadAboutUs();
    }
  }

  Future<void> loadAboutUs() async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final content = await repository.fetchAboutUs();
      aboutText.value = content;
    } catch (e) {
      errorMessage.value = 'Unable to fetch the latest About Us content.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshContent() async {
    await loadAboutUs();
  }
}
