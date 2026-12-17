import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/ad_service.dart';
import '../../../core/services/session_service.dart';
import '../../../core/widgets/country_flag.dart';
import '../../../data/models/prediction_model.dart';
import '../../../data/repositories/prediction_repository.dart';

class MptController extends GetxController with WidgetsBindingObserver {
  final PredictionRepository repository;
  final IAdService adService;

  MptController({
    required this.repository,
    IAdService? adService,
  }) : adService = adService ??
            (Get.isRegistered<IAdService>()
                ? Get.find<IAdService>()
                : (Get.isRegistered<AdService>() ? Get.find<AdService>() : AdService()));

  SessionService get sessionService {
    if (Get.isRegistered<SessionService>()) {
      return Get.find<SessionService>();
    }
    return Get.put(SessionService());
  }

  final Rx<PredictionModel> prediction = PredictionModel.empty('mpt').obs;
  final RxString currentSegment = 'mpt'.obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  bool get hasData => numbers3DList.isNotEmpty || baseNumbersList.isNotEmpty;

  /// Returns user-friendly segment display name for the selected segment under Malaysia
  String get segmentDisplayName {
    switch (currentSegment.value) {
      case 'daily_draw':
        return 'Daily Draw Grand Dragon / 9 Lotto';
      case 'east_malaysia':
        return 'Sabah 88, Sarawak, Sandakan';
      case 'mpt':
      default:
        return 'Magnum, Da Ma Cai, Sports Toto, MPT';
    }
  }

  /// Returns all 3D prediction numbers specific to the selected Malaysia segment
  List<String> get numbers3DList {
    final pred = prediction.value;
    if (pred.numbers3D != null && pred.numbers3D!.isNotEmpty) {
      if (pred.extra3D != null &&
          pred.extra3D!.isNotEmpty &&
          pred.numbers3D!.contains(pred.extra3D) &&
          pred.numbers3D!.first != pred.extra3D) {
        final list = List<String>.from(pred.numbers3D!);
        list.remove(pred.extra3D!);
        list.insert(0, pred.extra3D!);
        return list;
      }
      return pred.numbers3D!;
    }
    if (pred.abcNumbers != null && pred.abcNumbers!.isNotEmpty) {
      return pred.abcNumbers!;
    }
    if (pred.extra3D != null && pred.extra3D!.isNotEmpty) {
      return [pred.extra3D!];
    }
    return const [];
  }

  /// Returns all 4D base prediction numbers specific to the selected Malaysia segment
  List<String> get baseNumbersList {
    final pred = prediction.value;
    if (pred.baseNumbers.isNotEmpty) {
      return pred.baseNumbers;
    }
    if (pred.numbers4D != null && pred.numbers4D!.isNotEmpty) {
      return pred.numbers4D!;
    }
    return const [];
  }

  /// Returns 3D prediction number specific to the selected Malaysia segment (first number for backward compatibility)
  String get number3D {
    final pred = prediction.value;
    if (pred.extra3D != null && pred.extra3D!.isNotEmpty) {
      return pred.extra3D!;
    }
    final list = numbers3DList;
    return list.isNotEmpty ? list.first : '';
  }

  void setSegment(String segment) {
    if (currentSegment.value == segment) return;
    currentSegment.value = segment;
    sessionService.updateSelectedSegment(segment);
  }

  /// Prevents duplicate ad requests and multiple rapid navigation triggers
  final RxBool isNavigating = false.obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _resolveSegment();
    prediction.value = repository.getPredictionBySegment(currentSegment.value);
    ever(currentSegment, (_) => refreshPrediction(force: true));
    // Preload interstitial & rewarded ads so they are ready when navigating
    adService.loadInterstitialAd();
    adService.loadRewardedAd();
    refreshPrediction();
  }

  @override
  void onReady() {
    super.onReady();
    syncFromNavigationArguments();
  }

  /// Syncs segment and prediction state from active GetX route arguments / session.
  void syncFromNavigationArguments({dynamic args}) {
    final prevSeg = currentSegment.value;
    _resolveSegment(explicitArgs: args);
    prediction.value = repository.getPredictionBySegment(currentSegment.value);
    if (prevSeg != currentSegment.value || !hasData) {
      refreshPrediction(force: true);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refreshPrediction(force: true);
    }
  }

  void _resolveSegment({dynamic explicitArgs}) {
    final args = explicitArgs ?? Get.arguments;
    if (args is Map && args.containsKey('segment')) {
      currentSegment.value = args['segment'] as String;
    } else if (args is String && args.isNotEmpty) {
      currentSegment.value = args;
    } else if (sessionService.selectedSegment.value != null && sessionService.selectedSegment.value!.isNotEmpty) {
      currentSegment.value = sessionService.selectedSegment.value!;
    }
    sessionService.updateSelectedSegment(currentSegment.value);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    isNavigating.value = false;
    super.onClose();
  }

  Future<void> refreshPrediction({bool force = false}) async {
    if (isLoading.value && !force) return;
    final seg = currentSegment.value;
    final cached = repository.getPredictionBySegment(seg);
    prediction.value = cached;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final updated = await repository.fetchAndSyncPrediction(seg);
      if (updated != null) {
        prediction.value = updated;
      }
    } catch (_) {
      errorMessage.value = 'Unable to load predictions. Please check your connection and try again.';
    } finally {
      isLoading.value = false;
    }
  }

  /// Displays Google AdMob rewarded ad before navigating to VIP Number Watch
  void goToVipWatch() {
    if (isNavigating.value) return;
    isNavigating.value = true;

    sessionService.updateSelectedCountry('malaysia');
    sessionService.updateSelectedSegment(currentSegment.value);

    adService.showRewardedAd(
      onComplete: () {
        isNavigating.value = false;
        Get.toNamed(
          AppRoutes.vipWatch,
          arguments: {
            'country': 'malaysia',
            'countryType': CountryType.malaysia,
            'segment': currentSegment.value,
            'segmentName': segmentDisplayName,
          },
          preventDuplicates: false,
        );
        // Preload next rewarded ad
        adService.loadRewardedAd();
      },
    );
  }

  /// Displays Google AdMob advertisement before navigating to Monthly and Weekly Follow Number
  void goToMonthlyFollow() {
    if (isNavigating.value) return;
    isNavigating.value = true;

    sessionService.updateSelectedCountry('malaysia');
    sessionService.updateSelectedSegment(currentSegment.value);

    adService.showInterstitialAd(
      onComplete: () {
        isNavigating.value = false;
        Get.toNamed(
          AppRoutes.monthlyFollow,
          arguments: {
            'country': 'Malaysia',
            'countryType': CountryType.malaysia,
            'segment': currentSegment.value,
            'segmentName': segmentDisplayName,
          },
          preventDuplicates: false,
        );
        // Preload next interstitial ad
        adService.loadInterstitialAd();
      },
    );
  }
}
