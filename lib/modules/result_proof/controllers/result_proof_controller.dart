import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../../core/services/session_service.dart';
import '../../../data/repositories/results_repository.dart';

class ResultProofController extends GetxController with WidgetsBindingObserver {
  final ResultsRepository repository;

  ResultProofController({required this.repository});

  final RxList<Map<String, dynamic>> proofs = <Map<String, dynamic>>[].obs;
  final RxString selectedCountry = 'All'.obs; // 'All', 'Malaysia', 'Singapore', 'India'
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    proofs.assignAll(repository.getWinningProofs());
    _resolveInitialCountry();
    refreshProofs();
  }

  @override
  void onReady() {
    super.onReady();
    refreshProofs(force: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refreshProofs(force: true);
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  void _resolveInitialCountry() {
    if (Get.arguments != null) {
      if (Get.arguments is Map && (Get.arguments as Map)['country'] != null) {
        final c = (Get.arguments as Map)['country'].toString();
        selectedCountry.value = _normalizeCountryName(c);
        return;
      } else if (Get.arguments is String) {
        selectedCountry.value = _normalizeCountryName(Get.arguments as String);
        return;
      }
    }
    if (Get.isRegistered<SessionService>()) {
      final session = Get.find<SessionService>();
      final saved = session.selectedCountry.value;
      if (saved != null && saved.isNotEmpty) {
        selectedCountry.value = _normalizeCountryName(saved);
      }
    }
  }

  String _normalizeCountryName(String c) {
    final lower = c.toLowerCase().trim();
    if (lower.contains('singapore')) return 'Singapore';
    if (lower.contains('india') || lower.contains('kerala')) return 'India';
    if (lower.contains('malaysia')) return 'Malaysia';
    return 'All';
  }

  void filterByCountry(String country) {
    selectedCountry.value = country;
  }

  List<Map<String, dynamic>> get filteredProofs {
    if (selectedCountry.value == 'All') {
      return proofs;
    }
    final target = selectedCountry.value.toLowerCase();
    return proofs.where((p) {
      final country = (p['country'] ?? p['countryType'] ?? '').toString().toLowerCase();
      final market = (p['market'] ?? '').toString().toLowerCase();
      if (country.isNotEmpty && country.contains(target)) return true;
      if (market.contains(target)) return true;
      if (target == 'india' && (market.contains('kerala') || market.contains('dear'))) return true;
      if (target == 'singapore' && market.contains('singapore')) return true;
      if (target == 'malaysia' && (market.contains('magnum') || market.contains('toto') || market.contains('dragon'))) return true;
      return false;
    }).toList();
  }

  Future<void> refreshProofs({bool force = false}) async {
    if (isLoading.value && !force) return;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final live = await repository.fetchWinningProofs();
      proofs.assignAll(live);
    } catch (_) {
      errorMessage.value = 'Unable to load winning proofs. Please check your connection and try again.';
    } finally {
      isLoading.value = false;
    }
  }
}
