import 'package:get/get.dart';
import '../../../data/repositories/app_repository.dart';

class TermsController extends GetxController {
  final AppRepository repository;

  TermsController({required this.repository});

  final RxList<String> terms = <String>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    final initial = repository.getTerms();
    if (initial.isNotEmpty) {
      terms.assignAll(initial);
    }
    loadTerms();
  }

  @override
  void onReady() {
    super.onReady();
    if (!Get.testMode) {
      loadTerms();
    }
  }

  Future<void> loadTerms() async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final live = await repository.fetchTerms();
      terms.assignAll(live);
    } catch (_) {
      errorMessage.value = 'Unable to fetch the latest Terms & Conditions.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshTerms() async {
    await loadTerms();
  }
}
