import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/ad_service.dart';
import '../../../core/services/session_service.dart';
import '../../../core/widgets/country_flag.dart';
import '../../../data/models/prediction_model.dart';
import '../../../data/repositories/prediction_repository.dart';

class KeralaGuessingController extends GetxController with WidgetsBindingObserver {
  final PredictionRepository repository;
  final IAdService adService;

  KeralaGuessingController({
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

  final Rx<PredictionModel> prediction = PredictionModel.empty('kerala_dear').obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  bool get hasData => abcNumbersList.isNotEmpty || numbers4DList.isNotEmpty;

  /// Returns all ABC (3D) prediction numbers for Kerala Dear
  List<String> get abcNumbersList {
    final pred = prediction.value;
    if (pred.abcNumbers != null && pred.abcNumbers!.isNotEmpty) {
      return pred.abcNumbers!;
    }
    if (pred.numbers3D != null && pred.numbers3D!.isNotEmpty) {
      return pred.numbers3D!;
    }
    if (pred.extra3D != null && pred.extra3D!.isNotEmpty) {
      return [pred.extra3D!];
    }
    return const [];
  }

  /// Returns all 3D prediction numbers for Kerala Dear
  List<String> get numbers3DList => abcNumbersList;

  /// Returns all 4D prediction numbers for Kerala Dear
  List<String> get numbers4DList {
    final pred = prediction.value;
    if (pred.numbers4D != null && pred.numbers4D!.isNotEmpty) {
      return pred.numbers4D!;
    }
    if (pred.baseNumbers.isNotEmpty) {
      return pred.baseNumbers;
    }
    return const [];
  }

  /// Returns all base numbers for Kerala Dear
  List<String> get baseNumbersList => numbers4DList;

  /// Prevents duplicate ad requests and multiple rapid navigation triggers
  final RxBool isNavigating = false.obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    prediction.value = repository.getKeralaPrediction();
    // Preload interstitial & rewarded ads so they are ready when navigating
    adService.loadInterstitialAd();
    adService.loadRewardedAd();
    refreshPrediction();
  }

  @override
  void onReady() {
    super.onReady();
    refreshPrediction(force: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refreshPrediction(force: true);
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    isNavigating.value = false;
    super.onClose();
  }

  Future<void> refreshPrediction({bool force = false}) async {
    if (isLoading.value && !force) return;
    prediction.value = repository.getKeralaPrediction();
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final updated = await repository.fetchAndSyncPrediction('kerala_dear');
      if (updated != null) {
        prediction.value = updated;
      }
    } catch (_) {
      errorMessage.value = 'Unable to load Kerala Dear predictions. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  /// Displays Google AdMob rewarded ad before navigating to VIP Number Watch
  void goToVipWatch() {
    if (isNavigating.value) return;
    isNavigating.value = true;

    sessionService.updateSelectedCountry('india');
    sessionService.updateSelectedSegment('kerala_dear');

    adService.showRewardedAd(
      onComplete: () {
        isNavigating.value = false;
        Get.toNamed(
          AppRoutes.vipWatch,
          arguments: {
            'country': 'india',
            'countryType': CountryType.india,
            'segment': 'kerala_dear',
            'segmentName': 'Kerala Dear',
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

    sessionService.updateSelectedCountry('india');
    sessionService.updateSelectedSegment('kerala_dear');

    adService.showInterstitialAd(
      onComplete: () {
        isNavigating.value = false;
        Get.toNamed(
          AppRoutes.monthlyFollow,
          arguments: {
            'country': 'India',
            'countryType': CountryType.india,
            'segment': 'kerala_dear',
            'segmentName': 'Kerala Dear',
          },
          preventDuplicates: false,
        );
        // Preload next interstitial ad
        adService.loadInterstitialAd();
      },
    );
  }
}
