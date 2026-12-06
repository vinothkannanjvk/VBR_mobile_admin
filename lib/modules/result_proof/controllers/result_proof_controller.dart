import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../../data/repositories/results_repository.dart';

class ResultProofController extends GetxController with WidgetsBindingObserver {
  final ResultsRepository repository;

  ResultProofController({required this.repository});

  final RxList<Map<String, dynamic>> proofs = <Map<String, dynamic>>[].obs;
  final RxString selectedCountry = 'All'.obs; // 'All', 'Malaysia', 'Singapore', 'India'
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();
  Timer? _autoRefreshTimer;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    proofs.assignAll(repository.getWinningProofs());
    _resolveInitialCountry();
    refreshProofs();
    if (!Get.testMode && repository.provider.apiService != null) {
      _autoRefreshTimer = Timer.periodic(
        const Duration(seconds: 8),
        (_) => refreshProofs(force: true, silent: true),
      );
    }
  }

  @override
  void onReady() {
    super.onReady();
    syncFromNavigationArguments();
  }

  /// Re-resolves selected country filter and refreshes proofs on navigation.
  void syncFromNavigationArguments({dynamic args}) {
    _resolveInitialCountry(explicitArgs: args);
    refreshProofs(force: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refreshProofs(force: true, silent: true);
    }
  }

  @override
  void onClose() {
    _autoRefreshTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  void _resolveInitialCountry({dynamic explicitArgs}) {
    final args = explicitArgs ?? Get.arguments;
    if (args != null) {
      if (args is Map && args['country'] != null) {
        final c = args['country'].toString();
        selectedCountry.value = _normalizeCountryName(c);
        return;
      } else if (args is String) {
        selectedCountry.value = _normalizeCountryName(args);
        return;
      }
    }
    selectedCountry.value = 'All';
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

  Future<void> refreshProofs({bool force = false, bool silent = false}) async {
    if (isLoading.value && !force) return;
    if (!silent) {
      isLoading.value = true;
      errorMessage.value = null;
    }
    try {
      final live = await repository.fetchWinningProofs();
      proofs.assignAll(live);
    } catch (_) {
      if (!silent) {
        errorMessage.value = 'Unable to load winning proofs. Please check your connection and try again.';
      }
    } finally {
      if (!silent) {
        isLoading.value = false;
      }
    }
  }
}
