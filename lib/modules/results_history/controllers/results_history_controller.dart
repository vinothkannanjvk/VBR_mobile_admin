import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../../data/models/result_model.dart';
import '../../../data/repositories/results_repository.dart';

class ResultsHistoryController extends GetxController with WidgetsBindingObserver {
  final ResultsRepository repository;

  ResultsHistoryController({required this.repository});

  final RxInt selectedTab = 0.obs; // 0: Latest, 1: All
  final RxString selectedCountryFilter = 'All'.obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  late final RxList<ResultModel> latestResults;
  late final RxList<ResultModel> allResults;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    // Check if route argument specified initial tab
    if (Get.arguments is int) {
      selectedTab.value = Get.arguments as int;
    }
    latestResults = repository.getLatestResults().obs;
    allResults = repository.getAllResults().obs;
    refreshResults();
  }

  @override
  void onReady() {
    super.onReady();
    refreshResults(force: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refreshResults(force: true);
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  Future<void> refreshResults({bool force = false}) async {
    if (isLoading.value && !force) return;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final latest = await repository.fetchLatestResults();
      latestResults.assignAll(latest);
      final all = await repository.fetchAllResults();
      allResults.assignAll(all);
    } catch (_) {
      errorMessage.value = 'Unable to load draw results. Please check your connection and try again.';
    } finally {
      isLoading.value = false;
    }
  }

  void switchTab(int index) {
    selectedTab.value = index;
  }

  void setFilter(String filter) {
    selectedCountryFilter.value = filter;
  }

  List<ResultModel> get filteredAllResults {
    if (selectedCountryFilter.value == 'All') {
      return allResults;
    }
    return allResults.where((r) => r.filterCategory == selectedCountryFilter.value).toList();
  }
}
