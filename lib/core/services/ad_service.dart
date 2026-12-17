import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../app/theme/app_colors.dart';
import 'network_connectivity_service.dart';
import 'platform_env_stub.dart'
    if (dart.library.io) 'platform_env_io.dart';
export 'package:google_mobile_ads/google_mobile_ads.dart' show RewardItem;

/// Abstract Ad Service interface for testability and MVVM architecture.
abstract class IAdService {
  Future<void> initialize();
  void loadInterstitialAd();
  void showInterstitialAd({required VoidCallback onComplete});
  void loadRewardedAd();
  void showRewardedAd({
    required VoidCallback onComplete,
    void Function(RewardItem reward)? onUserEarnedReward,
  });
  bool get isInterstitialLoaded;
  bool get isRewardedLoaded;
  bool get isAdsEnabled;
  String get bannerAdUnitId;
  String get rewardedAdUnitId;
  void dispose();
}

/// Production implementation of Google Mobile Ads (AdMob) service.
/// Uses the official VBR AdMob App ID and Android ad unit IDs in release builds,
/// while automatically using official Google test ad units in debug runs and tests.
class AdService extends GetxService with WidgetsBindingObserver implements IAdService {
  // Official VBR AdMob App ID & Production Android Ad Unit IDs
  static const String admobAppId = 'ca-app-pub-5842635374091990~3642784302';
  static const String androidBannerProdId = 'ca-app-pub-5842635374091990/9962322637';
  static const String androidInterstitialProdId = 'ca-app-pub-5842635374091990/5634522826';
  static const String androidRewardedProdId = 'ca-app-pub-5842635374091990/8037711927';

  // Official Google AdMob Test Ad Unit IDs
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
  static const String androidRewardedTestId = 'ca-app-pub-3940256099942544/5224354917';
  static const String iosRewardedTestId = 'ca-app-pub-3940256099942544/1712485313';
  static const String androidNativeTestId = 'ca-app-pub-3940256099942544/2247696110';

  static const int _maxAdRetries = 4;
  static const List<int> _retryDelaysSeconds = [5, 12, 25, 60];
  static const Duration _loadWatchdogDuration = Duration(seconds: 25);
  static const Duration _adMaxCacheAge = Duration(minutes: 55);

  static Future<bool>? _sdkInitFuture;
  static bool _sdkInitialized = false;
  static int _sdkNotReadyAttempts = 0;

  /// Human-readable diagnostic helper for Google Mobile Ads `LoadAdError`.
  static String diagnoseAdError(LoadAdError error) {
    final msgLower = error.message.toLowerCase();
    if (error.code == 3 && msgLower.contains('account not approved')) {
      return 'AdMob account or app pending approval in AdMob Console (serving blocked by AdMob server).';
    }
    if (msgLower.contains('ad serving') || msgLower.contains('limit')) {
      return 'AdMob ad serving restriction or policy limit active on this account/app.';
    }
    switch (error.code) {
      case 0:
        return 'Internal AdMob SDK/server error (transient; retrying with backoff).';
      case 1:
        return 'Invalid ad request or mismatched Ad Unit ID / package configuration.';
      case 2:
        return 'Network connectivity or DNS timeout error.';
      case 3:
        return 'No-fill (AdMob has no ad inventory for this physical device/request right now).';
      case 8:
        return 'Missing or invalid AdMob App ID in AndroidManifest.xml.';
      default:
        return 'AdMob error code ${error.code}.';
    }
  }

  /// Shared idempotent MobileAds SDK initializer used both in `main()` and `AdService`.
  /// Includes an 8s timeout and checks adapter readiness so cold-start / kill-and-reopen
  /// races recover cleanly.
  static Future<bool> ensureSdkInitialized() async {
    if (_sdkInitialized) return true;
    if (_sdkInitFuture != null) return _sdkInitFuture!;

    final future = () async {
      try {
        final status = await MobileAds.instance.initialize().timeout(
          const Duration(seconds: 8),
        );
        final adapters = status.adapterStatuses.entries
            .map((e) => '${e.key}:${e.value.state.name}')
            .join(', ');
        final hasReady = status.adapterStatuses.isEmpty ||
            status.adapterStatuses.values
                .any((s) => s.state == AdapterInitializationState.ready);
        if (!hasReady && _sdkNotReadyAttempts < 2) {
          _sdkNotReadyAttempts++;
          _sdkInitialized = false;
          _sdkInitFuture = null;
          debugPrint(
            '[AdService] Google Mobile Ads SDK adapters not ready yet: [$adapters]. Will allow retry.',
          );
          return false;
        }
        _sdkInitialized = true;
        _sdkNotReadyAttempts = 0;
        debugPrint('[AdService] Google Mobile Ads SDK initialized. Adapters: [$adapters]');
        return true;
      } catch (e) {
        _sdkInitialized = false;
        _sdkInitFuture = null;
        debugPrint('[AdService] MobileAds initialize exception: $e');
        return false;
      }
    }();

    _sdkInitFuture = future;
    return future;
  }

  @override
  final bool isAdsEnabled;
  final bool useProductionAdUnits;

  AdService({bool? enableAds, bool? useProductionAdUnits})
      : isAdsEnabled = enableAds ?? (!kIsWeb && !_isTestEnvironment),
        useProductionAdUnits = useProductionAdUnits ?? kReleaseMode;

  static bool get _isTestEnvironment {
    if (kIsWeb) return false;
    if (Get.testMode) return true;
    if (Zone.current[#flutter.test] != null) return true;
    return isFlutterTestEnvironment();
  }

  bool _observerRegistered = false;
  bool _isDisposed = false;
  bool _isInitialized = false;

  InterstitialAd? _interstitialAd;
  DateTime? _interstitialLoadedAt;
  bool _isLoading = false;
  Completer<bool>? _loadCompleter;
  int _interstitialRetryCount = 0;
  Timer? _interstitialRetryTimer;
  Timer? _interstitialWatchdogTimer;

  RewardedAd? _rewardedAd;
  DateTime? _rewardedLoadedAt;
  bool _isRewardedLoading = false;
  Completer<bool>? _rewardedLoadCompleter;
  int _rewardedRetryCount = 0;
  Timer? _rewardedRetryTimer;
  Timer? _rewardedWatchdogTimer;

  bool _isShowingFullScreenAd = false;
  bool _isBufferingAd = false;
  Timer? _fullScreenAdWatchdogTimer;
  StreamSubscription<bool>? _connectivitySub;
  bool _isNetworkAvailable = true;

  @override
  bool get isInterstitialLoaded => _interstitialAd != null && !_isExpired(_interstitialLoadedAt);

  @override
  bool get isRewardedLoaded => _rewardedAd != null && !_isExpired(_rewardedLoadedAt);

  @override
  String get bannerAdUnitId {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return iosBannerTestId;
    }
    return useProductionAdUnits ? androidBannerProdId : androidBannerTestId;
  }

  String get interstitialAdUnitId {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return iosInterstitialVideoTestId;
    }
    return useProductionAdUnits
        ? androidInterstitialProdId
        : androidInterstitialVideoTestId;
  }

  @override
  String get rewardedAdUnitId {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return iosRewardedTestId;
    }
    return useProductionAdUnits ? androidRewardedProdId : androidRewardedTestId;
  }

  String get nativeAdUnitId {
    return androidNativeTestId;
  }

  bool _isExpired(DateTime? loadedAt) {
    if (loadedAt == null) return false;
    return DateTime.now().difference(loadedAt) >= _adMaxCacheAge;
  }

  void _discardExpiredCachedAds() {
    if (_interstitialAd != null && _isExpired(_interstitialLoadedAt)) {
      debugPrint('[AdService] Discarding expired cached interstitial ad.');
      try {
        _interstitialAd!.dispose();
      } catch (_) {}
      _interstitialAd = null;
      _interstitialLoadedAt = null;
    }
    if (_rewardedAd != null && _isExpired(_rewardedLoadedAt)) {
      debugPrint('[AdService] Discarding expired cached rewarded ad.');
      try {
        _rewardedAd!.dispose();
      } catch (_) {}
      _rewardedAd = null;
      _rewardedLoadedAt = null;
    }
  }

  @override
  void onInit() {
    super.onInit();
    if (!_observerRegistered && isAdsEnabled) {
      WidgetsBinding.instance.addObserver(this);
      _observerRegistered = true;
    }
    if (isAdsEnabled) {
      _connectivitySub?.cancel();
      _connectivitySub = NetworkConnectivityService.instance.onConnectivityChanged.listen((connected) {
        final wasOffline = !_isNetworkAvailable;
        _isNetworkAvailable = connected;
        if (!connected || _isDisposed || !isAdsEnabled) return;
        if (wasOffline || _interstitialRetryCount > 0 || _rewardedRetryCount > 0) {
          debugPrint('[AdService] Internet connectivity restored — resetting retries and preloading ads.');
          if (_interstitialAd == null && !_isLoading) {
            _interstitialRetryTimer?.cancel();
            _interstitialRetryCount = 0;
            loadInterstitialAd();
          }
          if (_rewardedAd == null && !_isRewardedLoading) {
            _rewardedRetryTimer?.cancel();
            _rewardedRetryCount = 0;
            loadRewardedAd();
          }
        }
      });
    }
    initialize();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_isDisposed || !isAdsEnabled) return;
    if (state == AppLifecycleState.resumed) {
      debugPrint('[AdService] App resumed to foreground. Verifying cached/preloaded ads.');
      if (_isShowingFullScreenAd) {
        _fullScreenAdWatchdogTimer?.cancel();
        _fullScreenAdWatchdogTimer = Timer(const Duration(seconds: 2), () {
          if (_isShowingFullScreenAd && !_isDisposed) {
            debugPrint('[AdService] Full-screen ad watchdog reset stale showing flag after resume.');
            _isShowingFullScreenAd = false;
            loadInterstitialAd();
            loadRewardedAd();
          }
        });
      }
      _discardExpiredCachedAds();
      if (_interstitialAd == null && !_isLoading) {
        _interstitialRetryTimer?.cancel();
        _interstitialRetryCount = 0;
        loadInterstitialAd();
      }
      if (_rewardedAd == null && !_isRewardedLoading) {
        _rewardedRetryTimer?.cancel();
        _rewardedRetryCount = 0;
        loadRewardedAd();
      }
    }
  }

  @override
  Future<void> initialize() async {
    if (!isAdsEnabled || _isDisposed) {
      if (!isAdsEnabled) {
        debugPrint('[AdService] Ads disabled on current platform/environment.');
      }
      return;
    }

    if (_isInitialized && _sdkInitialized) return;

    final initialized = await ensureSdkInitialized();
    _isInitialized = initialized;
    if (initialized && !_isDisposed) {
      loadInterstitialAd();
      loadRewardedAd();
    }
  }

  int _delayForAttempt(int attempt) {
    final idx = (attempt - 1).clamp(0, _retryDelaysSeconds.length - 1);
    return _retryDelaysSeconds[idx];
  }

  @override
  void loadInterstitialAd() {
    if (!isAdsEnabled || _isDisposed) return;
    _discardExpiredCachedAds();
    if (_interstitialAd != null || _isLoading) return;

    // Respect an already-scheduled exponential backoff retry timer rather than hammering AdMob.
    if (_interstitialRetryTimer?.isActive ?? false) {
      return;
    }
    // If previous retries were exhausted before a fresh user navigation/resume, allow a fresh cycle.
    if (_interstitialRetryCount >= _maxAdRetries) {
      _interstitialRetryCount = 0;
    }

    _isLoading = true;
    _loadCompleter = Completer<bool>();
    _interstitialWatchdogTimer?.cancel();
    _interstitialWatchdogTimer = Timer(_loadWatchdogDuration, () {
      if (!_isLoading || _isDisposed) return;
      debugPrint('[AdService] Interstitial ad load timed out (25s). Resetting state.');
      _isLoading = false;
      if (_loadCompleter != null && !_loadCompleter!.isCompleted) {
        _loadCompleter!.complete(false);
      }
      _scheduleInterstitialRetry();
    });

    if (_isInitialized && _sdkInitialized) {
      _executeInterstitialLoad();
    } else {
      ensureSdkInitialized().then((ok) {
        if (_isDisposed) return;
        _isInitialized = ok;
        if (ok) {
          _executeInterstitialLoad();
        } else {
          _interstitialWatchdogTimer?.cancel();
          _isLoading = false;
          if (_loadCompleter != null && !_loadCompleter!.isCompleted) {
            _loadCompleter!.complete(false);
          }
          _scheduleInterstitialRetry();
        }
      });
    }
  }

  void _executeInterstitialLoad() {
    if (_isDisposed) return;
    debugPrint('[AdService] Requesting interstitial video ad with unit ID: $interstitialAdUnitId');

    try {
      InterstitialAd.load(
        adUnitId: interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _interstitialWatchdogTimer?.cancel();
            if (_isDisposed) {
              ad.dispose();
              return;
            }
            _interstitialAd?.dispose();
            _interstitialAd = ad;
            _interstitialLoadedAt = DateTime.now();
            _isLoading = false;
            _interstitialRetryCount = 0;
            _interstitialRetryTimer?.cancel();
            debugPrint(
              '[AdService] Interstitial Video Ad loaded and ready (unit: $interstitialAdUnitId, responseId: ${ad.responseInfo?.responseId}, adapter: ${ad.responseInfo?.mediationAdapterClassName}).',
            );
            if (_loadCompleter != null && !_loadCompleter!.isCompleted) {
              _loadCompleter!.complete(true);
            }
          },
          onAdFailedToLoad: (LoadAdError error) {
            _interstitialWatchdogTimer?.cancel();
            _interstitialAd = null;
            _interstitialLoadedAt = null;
            _isLoading = false;
            debugPrint(
              '[AdService] Interstitial Video Ad failed to load (unit: $interstitialAdUnitId): code=${error.code}, domain=${error.domain}, message=${error.message}, hint=${diagnoseAdError(error)}',
            );
            if (_loadCompleter != null && !_loadCompleter!.isCompleted) {
              _loadCompleter!.complete(false);
            }
            _scheduleInterstitialRetry(errorCode: error.code);
          },
        ),
      );
    } catch (e) {
      _interstitialWatchdogTimer?.cancel();
      _isLoading = false;
      _interstitialAd = null;
      _interstitialLoadedAt = null;
      debugPrint('[AdService] InterstitialAd.load exception: $e');
      if (_loadCompleter != null && !_loadCompleter!.isCompleted) {
        _loadCompleter!.complete(false);
      }
      _scheduleInterstitialRetry();
    }
  }

  void _scheduleInterstitialRetry({int? errorCode}) {
    if (_isDisposed || !isAdsEnabled) return;
    final int maxAllowed = (errorCode == 1 || errorCode == 8) ? 1 : _maxAdRetries;
    if (_interstitialRetryCount >= maxAllowed) return;
    _interstitialRetryCount++;
    final delay = _delayForAttempt(_interstitialRetryCount);
    _interstitialRetryTimer?.cancel();
    debugPrint('[AdService] Scheduling interstitial retry $_interstitialRetryCount/$maxAllowed in ${delay}s.');
    _interstitialRetryTimer = Timer(Duration(seconds: delay), () {
      if (!_isDisposed) {
        loadInterstitialAd();
      }
    });
  }

  @override
  void loadRewardedAd() {
    if (!isAdsEnabled || _isDisposed) return;
    _discardExpiredCachedAds();
    if (_rewardedAd != null || _isRewardedLoading) return;

    if (_rewardedRetryTimer?.isActive ?? false) {
      return;
    }
    if (_rewardedRetryCount >= _maxAdRetries) {
      _rewardedRetryCount = 0;
    }

    _isRewardedLoading = true;
    _rewardedLoadCompleter = Completer<bool>();
    _rewardedWatchdogTimer?.cancel();
    _rewardedWatchdogTimer = Timer(_loadWatchdogDuration, () {
      if (!_isRewardedLoading || _isDisposed) return;
      debugPrint('[AdService] Rewarded ad load timed out (25s). Resetting state.');
      _isRewardedLoading = false;
      if (_rewardedLoadCompleter != null && !_rewardedLoadCompleter!.isCompleted) {
        _rewardedLoadCompleter!.complete(false);
      }
      _scheduleRewardedRetry();
    });

    if (_isInitialized && _sdkInitialized) {
      _executeRewardedLoad();
    } else {
      ensureSdkInitialized().then((ok) {
        if (_isDisposed) return;
        _isInitialized = ok;
        if (ok) {
          _executeRewardedLoad();
        } else {
          _rewardedWatchdogTimer?.cancel();
          _isRewardedLoading = false;
          if (_rewardedLoadCompleter != null && !_rewardedLoadCompleter!.isCompleted) {
            _rewardedLoadCompleter!.complete(false);
          }
          _scheduleRewardedRetry();
        }
      });
    }
  }

  void _executeRewardedLoad() {
    if (_isDisposed) return;
    debugPrint('[AdService] Requesting rewarded ad with unit ID: $rewardedAdUnitId');

    try {
      RewardedAd.load(
        adUnitId: rewardedAdUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (RewardedAd ad) {
            _rewardedWatchdogTimer?.cancel();
            if (_isDisposed) {
              ad.dispose();
              return;
            }
            _rewardedAd?.dispose();
            _rewardedAd = ad;
            _rewardedLoadedAt = DateTime.now();
            _isRewardedLoading = false;
            _rewardedRetryCount = 0;
            _rewardedRetryTimer?.cancel();
            debugPrint(
              '[AdService] Rewarded Ad loaded and ready (unit: $rewardedAdUnitId, responseId: ${ad.responseInfo?.responseId}, adapter: ${ad.responseInfo?.mediationAdapterClassName}).',
            );
            if (_rewardedLoadCompleter != null && !_rewardedLoadCompleter!.isCompleted) {
              _rewardedLoadCompleter!.complete(true);
            }
          },
          onAdFailedToLoad: (LoadAdError error) {
            _rewardedWatchdogTimer?.cancel();
            _rewardedAd = null;
            _rewardedLoadedAt = null;
            _isRewardedLoading = false;
            debugPrint(
              '[AdService] Rewarded Ad failed to load (unit: $rewardedAdUnitId): code=${error.code}, domain=${error.domain}, message=${error.message}, hint=${diagnoseAdError(error)}',
            );
            if (_rewardedLoadCompleter != null && !_rewardedLoadCompleter!.isCompleted) {
              _rewardedLoadCompleter!.complete(false);
            }
            _scheduleRewardedRetry(errorCode: error.code);
          },
        ),
      );
    } catch (e) {
      _rewardedWatchdogTimer?.cancel();
      _isRewardedLoading = false;
      _rewardedAd = null;
      _rewardedLoadedAt = null;
      debugPrint('[AdService] RewardedAd.load exception: $e');
      if (_rewardedLoadCompleter != null && !_rewardedLoadCompleter!.isCompleted) {
        _rewardedLoadCompleter!.complete(false);
      }
      _scheduleRewardedRetry();
    }
  }

  void _scheduleRewardedRetry({int? errorCode}) {
    if (_isDisposed || !isAdsEnabled) return;
    final int maxAllowed = (errorCode == 1 || errorCode == 8) ? 1 : _maxAdRetries;
    if (_rewardedRetryCount >= maxAllowed) return;
    _rewardedRetryCount++;
    final delay = _delayForAttempt(_rewardedRetryCount);
    _rewardedRetryTimer?.cancel();
    debugPrint('[AdService] Scheduling rewarded retry $_rewardedRetryCount/$maxAllowed in ${delay}s.');
    _rewardedRetryTimer = Timer(Duration(seconds: delay), () {
      if (!_isDisposed) {
        loadRewardedAd();
      }
    });
  }

  void _showWithLoadingBuffer({
    required Completer<bool> completer,
    required VoidCallback onAdReady,
    required VoidCallback onSkipOrFail,
  }) {
    _isBufferingAd = true;
    bool handled = false;
    Timer? timeoutTimer;

    final NavigatorState? navigator = Get.key.currentState;
    DialogRoute<void>? dialogRoute;

    void dismissDialog() {
      final route = dialogRoute;
      dialogRoute = null;
      if (route != null && navigator != null && route.isActive) {
        try {
          navigator.removeRoute(route);
        } catch (_) {}
      }
    }

    if (navigator != null && Get.context != null) {
      dialogRoute = DialogRoute<void>(
        context: Get.context!,
        barrierDismissible: false,
        builder: (_) => PopScope(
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
                        if (handled) return;
                        handled = true;
                        _isBufferingAd = false;
                        timeoutTimer?.cancel();
                        dismissDialog();
                        debugPrint('[AdService] User clicked Skip on loading dialog.');
                        onSkipOrFail();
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
      );
      navigator.push(dialogRoute!);
    }

    timeoutTimer = Timer(const Duration(milliseconds: 5000), () {
      if (handled) return;
      handled = true;
      _isBufferingAd = false;
      dismissDialog();
      debugPrint('[AdService] Video ad wait timeout elapsed (5s). Proceeding to navigation.');
      onSkipOrFail();
    });

    completer.future.then((success) {
      if (handled) return;
      handled = true;
      _isBufferingAd = false;
      timeoutTimer?.cancel();
      dismissDialog();
      if (success) {
        onAdReady();
      } else {
        onSkipOrFail();
      }
    });
  }

  @override
  void showInterstitialAd({required VoidCallback onComplete}) {
    if (!isAdsEnabled || _isDisposed) {
      onComplete();
      return;
    }

    bool hasCompleted = false;
    void safeComplete() {
      if (!hasCompleted) {
        hasCompleted = true;
        onComplete();
      }
    }

    if (_isShowingFullScreenAd || _isBufferingAd) {
      debugPrint('[AdService] Full-screen ad already active or buffering. Avoiding overlapping interstitial.');
      safeComplete();
      return;
    }

    _discardExpiredCachedAds();

    if (_interstitialAd != null) {
      debugPrint('[AdService] Cached interstitial video ad available. Displaying immediately.');
      _displayInterstitial(_interstitialAd!, safeComplete);
      return;
    }

    if (_isLoading && _loadCompleter != null && !_loadCompleter!.isCompleted) {
      debugPrint('[AdService] Interstitial ad is buffering. Waiting for buffer...');
      _showWithLoadingBuffer(
        completer: _loadCompleter!,
        onAdReady: () {
          _discardExpiredCachedAds();
          if (_interstitialAd != null && !_isShowingFullScreenAd) {
            _displayInterstitial(_interstitialAd!, safeComplete);
          } else {
            safeComplete();
            loadInterstitialAd();
          }
        },
        onSkipOrFail: () {
          safeComplete();
          loadInterstitialAd();
        },
      );
      return;
    }

    debugPrint('[AdService] Interstitial ad not cached and not loading. Triggering load and navigating directly.');
    safeComplete();
    loadInterstitialAd();
  }

  @override
  void showRewardedAd({
    required VoidCallback onComplete,
    void Function(RewardItem reward)? onUserEarnedReward,
  }) {
    if (!isAdsEnabled || _isDisposed) {
      onComplete();
      return;
    }

    bool hasCompleted = false;
    void safeComplete() {
      if (!hasCompleted) {
        hasCompleted = true;
        onComplete();
      }
    }

    if (_isShowingFullScreenAd || _isBufferingAd) {
      debugPrint('[AdService] Full-screen ad already active or buffering. Avoiding overlapping rewarded ad.');
      safeComplete();
      return;
    }

    _discardExpiredCachedAds();

    if (_rewardedAd != null) {
      debugPrint('[AdService] Cached rewarded ad available. Displaying immediately.');
      _displayRewarded(_rewardedAd!, safeComplete, onUserEarnedReward);
      return;
    }

    if (_isRewardedLoading &&
        _rewardedLoadCompleter != null &&
        !_rewardedLoadCompleter!.isCompleted) {
      debugPrint('[AdService] Rewarded ad is buffering. Waiting for buffer...');
      _showWithLoadingBuffer(
        completer: _rewardedLoadCompleter!,
        onAdReady: () {
          _discardExpiredCachedAds();
          if (_rewardedAd != null && !_isShowingFullScreenAd) {
            _displayRewarded(_rewardedAd!, safeComplete, onUserEarnedReward);
          } else {
            safeComplete();
            loadRewardedAd();
          }
        },
        onSkipOrFail: () {
          safeComplete();
          loadRewardedAd();
        },
      );
      return;
    }

    debugPrint('[AdService] Rewarded ad not cached and not loading. Triggering load and navigating directly.');
    safeComplete();
    loadRewardedAd();
  }

  void _displayInterstitial(InterstitialAd ad, VoidCallback onComplete) {
    _interstitialAd = null;
    _interstitialLoadedAt = null;
    _isShowingFullScreenAd = true;
    bool adDisposed = false;

    void disposeOnce(InterstitialAd target) {
      if (!adDisposed) {
        adDisposed = true;
        try {
          target.dispose();
        } catch (_) {}
      }
    }

    try {
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdShowedFullScreenContent: (_) {
          debugPrint('[AdService] Full-screen interstitial video ad displayed.');
        },
        onAdDismissedFullScreenContent: (ad) {
          _fullScreenAdWatchdogTimer?.cancel();
          debugPrint('[AdService] Interstitial video ad dismissed/skipped by user; disposing instance.');
          _isShowingFullScreenAd = false;
          disposeOnce(ad);
          onComplete();
          loadInterstitialAd();
        },
        onAdFailedToShowFullScreenContent: (ad, AdError error) {
          _fullScreenAdWatchdogTimer?.cancel();
          debugPrint('[AdService] Interstitial video ad failed to show: code=${error.code}, message=${error.message}; disposing instance.');
          _isShowingFullScreenAd = false;
          disposeOnce(ad);
          onComplete();
          loadInterstitialAd();
        },
      );
      ad.show();
    } catch (e) {
      debugPrint('[AdService] Error showing interstitial ad: $e. Proceeding to navigation.');
      _isShowingFullScreenAd = false;
      disposeOnce(ad);
      onComplete();
      loadInterstitialAd();
    }
  }

  void _displayRewarded(
    RewardedAd ad,
    VoidCallback onComplete,
    void Function(RewardItem reward)? onUserEarnedReward,
  ) {
    _rewardedAd = null;
    _rewardedLoadedAt = null;
    _isShowingFullScreenAd = true;
    bool adDisposed = false;

    void disposeOnce(RewardedAd target) {
      if (!adDisposed) {
        adDisposed = true;
        try {
          target.dispose();
        } catch (_) {}
      }
    }

    try {
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdShowedFullScreenContent: (_) {
          debugPrint('[AdService] Full-screen rewarded ad displayed.');
        },
        onAdDismissedFullScreenContent: (ad) {
          _fullScreenAdWatchdogTimer?.cancel();
          debugPrint('[AdService] Rewarded ad dismissed; disposing instance.');
          _isShowingFullScreenAd = false;
          disposeOnce(ad);
          onComplete();
          loadRewardedAd();
        },
        onAdFailedToShowFullScreenContent: (ad, AdError error) {
          _fullScreenAdWatchdogTimer?.cancel();
          debugPrint('[AdService] Rewarded ad failed to show: code=${error.code}, message=${error.message}; disposing instance.');
          _isShowingFullScreenAd = false;
          disposeOnce(ad);
          onComplete();
          loadRewardedAd();
        },
      );
      ad.show(
        onUserEarnedReward: (AdWithoutView _, RewardItem reward) {
          debugPrint('[AdService] Reward earned: ${reward.amount} ${reward.type}');
          onUserEarnedReward?.call(reward);
        },
      );
    } catch (e) {
      debugPrint('[AdService] Error showing rewarded ad: $e');
      _isShowingFullScreenAd = false;
      disposeOnce(ad);
      onComplete();
      loadRewardedAd();
    }
  }

  @override
  void onClose() {
    dispose();
    super.onClose();
  }

  @override
  void dispose() {
    _isDisposed = true;
    if (_observerRegistered) {
      WidgetsBinding.instance.removeObserver(this);
      _observerRegistered = false;
    }
    _connectivitySub?.cancel();
    _connectivitySub = null;
    _fullScreenAdWatchdogTimer?.cancel();
    _fullScreenAdWatchdogTimer = null;
    _interstitialRetryTimer?.cancel();
    _interstitialWatchdogTimer?.cancel();
    _rewardedRetryTimer?.cancel();
    _rewardedWatchdogTimer?.cancel();
    _interstitialAd?.dispose();
    _interstitialAd = null;
    _interstitialLoadedAt = null;
    _isLoading = false;
    _rewardedAd?.dispose();
    _rewardedAd = null;
    _rewardedLoadedAt = null;
    _isRewardedLoading = false;
    _isShowingFullScreenAd = false;
    _isBufferingAd = false;
  }
}
