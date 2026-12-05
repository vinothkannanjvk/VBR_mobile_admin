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

  void _navigateWithInterstitialAd({
    String? countryKey,
    required String route,
  }) {
    if (isNavigating.value) return;
    isNavigating.value = true;

    if (countryKey != null) {
      sessionService.updateSelectedCountry(countryKey);
    }

    adService.showInterstitialAd(
      onComplete: () {
        isNavigating.value = false;
        Get.toNamed(route);
        // Preload ad again for when user returns to select country
        adService.loadInterstitialAd();
      },
    );
  }

  /// Handles Malaysia selection with AdMob interstitial ad.
  void onSelectMalaysia() {
    _navigateWithInterstitialAd(
      countryKey: 'malaysia',
      route: AppRoutes.countryHome,
    );
  }

  /// Handles Singapore selection with AdMob interstitial ad.
  void onSelectSingapore() {
    _navigateWithInterstitialAd(
      countryKey: 'singapore',
      route: AppRoutes.pool,
    );
  }

  /// Handles India selection with AdMob interstitial ad.
  void onSelectIndia() {
    _navigateWithInterstitialAd(
      countryKey: 'india',
      route: AppRoutes.indiaHome,
    );
  }

  /// Displays Google AdMob video ad before navigating to Result & Proof,
  /// reusing the same interstitial ad flow as VIP Number Watch.
  void onSelectResultProof() {
    _navigateWithInterstitialAd(
      route: AppRoutes.resultProof,
    );
  }
}
