import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/ad_service.dart';
import '../../../core/services/session_service.dart';

class SelectCountryController extends GetxController {
  final IAdService adService;

  SelectCountryController({IAdService? adService})
      : adService = adService ??
            (Get.isRegistered<IAdService>()
                ? Get.find<IAdService>()
                : (Get.isRegistered<AdService>() ? Get.find<AdService>() : AdService()));

  SessionService get sessionService {
    if (Get.isRegistered<SessionService>()) {
      return Get.find<SessionService>();
    }
    return Get.put(SessionService());
  }

  /// Prevents multiple navigation triggers and duplicate ad requests on rapid user taps.
  final RxBool isNavigating = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Preload an interstitial ad when the page initializes so it's ready when user selects a country
    adService.loadInterstitialAd();
  }

  @override
  void onClose() {
    isNavigating.value = false;
    super.onClose();
  }

  /// Handles Malaysia selection with AdMob interstitial ad.
  void onSelectMalaysia() {
    if (isNavigating.value) return;
    isNavigating.value = true;

    sessionService.updateSelectedCountry('malaysia');

    adService.showInterstitialAd(
      onComplete: () {
        isNavigating.value = false;
        Get.toNamed(AppRoutes.countryHome);
        // Preload ad again for when user returns to select country
        adService.loadInterstitialAd();
      },
    );
  }

  /// Handles Singapore selection with AdMob interstitial ad.
  void onSelectSingapore() {
    if (isNavigating.value) return;
    isNavigating.value = true;

    sessionService.updateSelectedCountry('singapore');

    adService.showInterstitialAd(
      onComplete: () {
        isNavigating.value = false;
        Get.toNamed(AppRoutes.pool);
        adService.loadInterstitialAd();
      },
    );
  }

  /// Handles India selection with AdMob interstitial ad.
  void onSelectIndia() {
    if (isNavigating.value) return;
    isNavigating.value = true;

    sessionService.updateSelectedCountry('india');

    adService.showInterstitialAd(
      onComplete: () {
        isNavigating.value = false;
        Get.toNamed(AppRoutes.indiaHome);
        adService.loadInterstitialAd();
      },
    );
  }

  /// Direct navigation to Result Proof (not a country selection).
  void onSelectResultProof() {
    Get.toNamed(AppRoutes.resultProof);
  }
}
