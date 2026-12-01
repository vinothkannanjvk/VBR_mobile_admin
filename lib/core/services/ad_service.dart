import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../app/theme/app_colors.dart';
import 'platform_env_stub.dart'
    if (dart.library.io) 'platform_env_io.dart';

/// Abstract Ad Service interface for testability and MVVM architecture.
abstract class IAdService {
  Future<void> initialize();
  void loadInterstitialAd();
  void showInterstitialAd({required VoidCallback onComplete});
  bool get isInterstitialLoaded;
  bool get isAdsEnabled;
  String get bannerAdUnitId;
  void dispose();
}

/// Production implementation of Google Mobile Ads (AdMob) service.
/// Uses official Google test ad unit IDs for development & verification.
class AdService extends GetxService implements IAdService {
  // Official Google AdMob Test Ad Unit IDs for Banner Ads (Adaptive, Video, Animated, Static)
  // Android Banner: ca-app-pub-3940256099942544/6300978111
  // iOS Banner: ca-app-pub-3940256099942544/2934735716
  static const String androidBannerTestId = 'ca-app-pub-3940256099942544/6300978111';
  static const String iosBannerTestId = 'ca-app-pub-3940256099942544/2934735716';

  // Official Google AdMob Test Ad Unit IDs for Interstitial Video
  // Android Interstitial Video: ca-app-pub-3940256099942544/8691691433
  // iOS Interstitial Video: ca-app-pub-3940256099942544/5135589807
  static const String androidInterstitialVideoTestId = 'ca-app-pub-3940256099942544/8691691433';
  static const String iosInterstitialVideoTestId = 'ca-app-pub-3940256099942544/5135589807';

  // Standard static interstitial test IDs kept for fallback
  static const String androidInterstitialTestId = 'ca-app-pub-3940256099942544/1033173712';
  static const String iosInterstitialTestId = 'ca-app-pub-3940256099942544/4411468910';

  @override
  final bool isAdsEnabled;

  AdService({bool? enableAds})
      : isAdsEnabled = enableAds ?? (!kIsWeb && !_isTestEnvironment);

  static bool get _isTestEnvironment {
    if (kIsWeb) return false;
    if (Get.testMode) return true;
    if (Zone.current[#flutter.test] != null) return true;
    return isFlutterTestEnvironment();
  }

  InterstitialAd? _interstitialAd;
  bool _isLoading = false;
  bool _isInitialized = false;
  Completer<bool>? _loadCompleter;

  @override
  bool get isInterstitialLoaded => _interstitialAd != null;

  /// Returns the Banner test ad unit ID based on running platform.
  @override
  String get bannerAdUnitId {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return iosBannerTestId;
    }
    return androidBannerTestId;
  }

  /// Returns the Interstitial Video test ad unit ID based on running platform.
  String get interstitialAdUnitId {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return iosInterstitialVideoTestId;
    }
    return androidInterstitialVideoTestId;
  }

  @override
  void onInit() {
    super.onInit();
    initialize();
  }

  @override
  Future<void> initialize() async {
    // AdMob is not supported on Web or in headless test environments
    if (!isAdsEnabled) {
      debugPrint('[AdService] Ads disabled on current platform/environment.');
      return;
    }

    if (_isInitialized) return;

    try {
      await MobileAds.instance.initialize();
      _isInitialized = true;
      debugPrint('[AdService] Google Mobile Ads initialized successfully.');
      loadInterstitialAd();
    } catch (e) {
      debugPrint('[AdService] MobileAds initialize exception: $e');
    }
  }

  @override
  void loadInterstitialAd() {
    if (!isAdsEnabled) return;

    // Prevent duplicate loading requests if already cached or in-flight
    if (_interstitialAd != null || _isLoading) return;

    _isLoading = true;
    _loadCompleter = Completer<bool>();
    debugPrint('[AdService] Requesting interstitial video ad with unit ID: $interstitialAdUnitId');

    try {
      InterstitialAd.load(
        adUnitId: interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _interstitialAd = ad;
            _isLoading = false;
            debugPrint('[AdService] Interstitial Video Ad loaded and ready.');
            if (_loadCompleter != null && !_loadCompleter!.isCompleted) {
              _loadCompleter!.complete(true);
            }
          },
          onAdFailedToLoad: (LoadAdError error) {
            _interstitialAd = null;
            _isLoading = false;
            debugPrint(
              '[AdService] Interstitial Video Ad failed to load: code=${error.code}, message=${error.message}, domain=${error.domain}',
            );
            if (_loadCompleter != null && !_loadCompleter!.isCompleted) {
              _loadCompleter!.complete(false);
            }
          },
        ),
      );
    } catch (e) {
      _isLoading = false;
      _interstitialAd = null;
      debugPrint('[AdService] InterstitialAd.load exception: $e');
      if (_loadCompleter != null && !_loadCompleter!.isCompleted) {
        _loadCompleter!.complete(false);
      }
    }
  }

  @override
  void showInterstitialAd({required VoidCallback onComplete}) {
    // If ads are disabled on current platform/environment, proceed directly
    if (!isAdsEnabled) {
      onComplete();
      return;
    }

    // Prevent multiple navigation triggers
    bool hasCompleted = false;
    void safeComplete() {
      if (!hasCompleted) {
        hasCompleted = true;
        onComplete();
      }
    }

    // Case 1: Ad is already in memory -> Show full-screen video ad immediately!
    if (_interstitialAd != null) {
      debugPrint('[AdService] Cached interstitial video ad available. Displaying immediately.');
      _displayAd(_interstitialAd!, safeComplete);
      return;
    }

    // Case 2: Ad is currently buffering/downloading over network -> Wait up to 5s for video buffering
    if (_isLoading && _loadCompleter != null) {
      debugPrint('[AdService] Video ad is downloading in background. Waiting for buffer...');

      bool isDialogActive = false;
      Timer? timeoutTimer;

      void dismissDialog() {
        if (isDialogActive) {
          isDialogActive = false;
          if (Get.isDialogOpen ?? false) {
            Get.back();
          }
        }
      }

      if (Get.context != null) {
        isDialogActive = true;
        Get.dialog(
          PopScope(
            canPop: false,
            child: Material(
              color: Colors.transparent,
              child: Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 28),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F224D), Color(0xFF081430)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.goldBorder, width: 1.3),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.goldPrimary.withOpacity(0.25),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: AppColors.goldLight,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Flexible(
                        child: Text(
                          'Loading Video Ad...',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () {
                          timeoutTimer?.cancel();
                          dismissDialog();
                          debugPrint('[AdService] User clicked Skip on loading dialog.');
                          safeComplete();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1B366B),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.goldBorder, width: 0.8),
                          ),
                          child: const Text(
                            'Skip',
                            style: TextStyle(
                              color: AppColors.goldLight,
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          barrierDismissible: false,
        );
      }

      timeoutTimer = Timer(const Duration(milliseconds: 5000), () {
        dismissDialog();
        debugPrint('[AdService] Video ad wait timeout elapsed (5s). Proceeding to navigation.');
        safeComplete();
      });

      _loadCompleter!.future.then((success) {
        if (timeoutTimer != null && !timeoutTimer.isActive) return;
        timeoutTimer?.cancel();
        dismissDialog();

        if (success && _interstitialAd != null) {
          _displayAd(_interstitialAd!, safeComplete);
        } else {
          debugPrint('[AdService] Video ad loading completed with failure. Proceeding to navigation.');
          safeComplete();
          loadInterstitialAd();
        }
      });
      return;
    }

    // Case 3: Ad is not loaded and not in flight -> Trigger load and proceed directly
    debugPrint('[AdService] Ad not cached and not loading. Triggering load and navigating directly.');
    safeComplete();
    loadInterstitialAd();
  }

  void _displayAd(InterstitialAd ad, VoidCallback onComplete) {
    _interstitialAd = null;

    try {
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdShowedFullScreenContent: (ad) {
          debugPrint('[AdService] Full-screen interstitial video ad displayed.');
        },
        onAdDismissedFullScreenContent: (ad) {
          debugPrint('[AdService] Interstitial video ad dismissed/skipped by user.');
          ad.dispose();
          onComplete();
          // Preload next video ad for subsequent country selection
          loadInterstitialAd();
        },
        onAdFailedToShowFullScreenContent: (ad, AdError error) {
          debugPrint('[AdService] Interstitial video ad failed to show: $error.');
          ad.dispose();
          onComplete();
          loadInterstitialAd();
        },
      );

      ad.show();
    } catch (e) {
      debugPrint('[AdService] Error showing video ad: $e. Proceeding to navigation.');
      try {
        ad.dispose();
      } catch (_) {}
      onComplete();
      loadInterstitialAd();
    }
  }

  @override
  void dispose() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
    _isLoading = false;
  }
}
