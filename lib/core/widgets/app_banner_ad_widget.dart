import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../services/ad_service.dart';
import '../services/network_connectivity_service.dart';

/// Shared route observer so banner ads pause background retries when covered
/// by another route and reload cleanly when navigated back into view.
final RouteObserver<ModalRoute<dynamic>> appBannerRouteObserver =
    RouteObserver<ModalRoute<dynamic>>();

/// Reusable Google AdMob Banner Ad Widget for Flutter Mobile.
///
/// Features:
/// - Supports Adaptive, Animated, and Video Banner creatives served by Google AdMob.
/// - Ensures the AdMob SDK is initialized before loading banners after cold starts/restarts.
/// - Calculates adaptive banner size dynamically from the actual available container width
///   and verifies the resulting ad fits without triggering "Not enough space to show ad".
/// - Avoids `ClipRRect` over `AdWidget` PlatformViews to prevent blank-frame GPU compositing
///   issues on physical Android devices.
/// - Collapses to `SizedBox.shrink()` (0 height) when loading or if ad fails to load,
///   ensuring no blank or empty containers are displayed.
/// - Handles app background/foreground transitions (`WidgetsBindingObserver`),
///   route navigation visibility (`RouteAware`), and network restoration (`INetworkConnectivityService`).
/// - Guards against stalled platform load callbacks via a 20s watchdog timer.
/// - Automatically disposes BannerAd resources (including in-flight loads) on unmount.
/// - Controlled exponential backoff retry mechanism on network / no-fill responses.
/// - Complies with Google AdMob placement policies (adds safe separation & "ADVERTISEMENT" badge).
/// - Safe on Web & Unit Test environments (instantly returns empty widget without native calls).
class AppBannerAdWidget extends StatefulWidget {
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final double? customWidth;
  final IAdService? adService;
  final INetworkConnectivityService? connectivityService;

  const AppBannerAdWidget({
    super.key,
    this.margin,
    this.padding,
    this.customWidth,
    this.adService,
    this.connectivityService,
  });

  /// Returns a human-readable diagnostic hint for common AdMob `LoadAdError` codes.
  static String diagnoseLoadError(LoadAdError error) {
    final msgLower = error.message.toLowerCase();
    if (error.code == 3 && msgLower.contains('account not approved')) {
      return 'AdMob account or app is pending approval in AdMob Console (ads blocked by AdMob server).';
    }
    switch (error.code) {
      case 0:
        return 'Internal AdMob SDK/server error (transient; retrying with backoff).';
      case 1:
        return 'Invalid ad request or ad unit configuration (check Ad Unit ID / app package).';
      case 2:
        return 'Network connectivity error (device offline, DNS failure, or timeout).';
      case 3:
        return 'No-fill response (AdMob currently has no ad inventory for this slot/device).';
      case 8:
        return 'Missing or invalid AdMob App ID in AndroidManifest.xml.';
      default:
        return 'AdMob load error code ${error.code}.';
    }
  }

  @override
  State<AppBannerAdWidget> createState() => _AppBannerAdWidgetState();
}

class _AppBannerAdWidgetState extends State<AppBannerAdWidget>
    with WidgetsBindingObserver, RouteAware {
  BannerAd? _bannerAd;
  BannerAd? _inFlightBannerAd;
  DateTime? _bannerLoadedAt;
  bool _isLoaded = false;
  bool _isLoading = false;
  bool _isRouteVisible = true;
  bool _isAppForeground = true;
  bool _isNetworkAvailable = true;
  int _retryCount = 0;

  static const int _maxRetries = 6;
  static const List<int> _retryDelaysSeconds = [4, 8, 16, 30, 60, 60];
  static const Duration _loadWatchdogDuration = Duration(seconds: 20);
  static const Duration _bannerMaxAge = Duration(minutes: 55);

  Timer? _retryTimer;
  Timer? _loadWatchdogTimer;
  StreamSubscription<bool>? _connectivitySub;
  double? _measuredAvailableWidth;
  ModalRoute<dynamic>? _subscribedRoute;
  BannerAd? _loggedRenderedAd;

  IAdService get _effectiveAdService {
    if (widget.adService != null) return widget.adService!;
    if (Get.isRegistered<IAdService>()) return Get.find<IAdService>();
    if (Get.isRegistered<AdService>()) return Get.find<AdService>();
    return Get.put<AdService>(AdService(), permanent: true);
  }

  INetworkConnectivityService get _effectiveConnectivity {
    if (widget.connectivityService != null) return widget.connectivityService!;
    if (Get.isRegistered<INetworkConnectivityService>()) {
      return Get.find<INetworkConnectivityService>();
    }
    return NetworkConnectivityService.instance;
  }

  bool get _isBannerExpired {
    if (_bannerLoadedAt == null) return false;
    return DateTime.now().difference(_bannerLoadedAt!) >= _bannerMaxAge;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _subscribeConnectivity();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadBannerAd();
      }
    });
  }

  void _subscribeConnectivity() {
    _connectivitySub?.cancel();
    _connectivitySub = _effectiveConnectivity.onConnectivityChanged.listen((connected) {
      final wasOffline = !_isNetworkAvailable;
      _isNetworkAvailable = connected;
      if (!mounted) return;
      if (!connected) {
        debugPrint('[AppBannerAdWidget] Network lost — pausing banner retry timers.');
        _retryTimer?.cancel();
        return;
      }
      if ((wasOffline || _retryCount > 0) && !_isLoaded && !_isLoading && _isRouteVisible && _isAppForeground) {
        debugPrint('[AppBannerAdWidget] Internet connectivity restored — resetting retries and reloading banner.');
        _retryCount = 0;
        _retryTimer?.cancel();
        _loadBannerAd();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null && !identical(route, _subscribedRoute)) {
      appBannerRouteObserver.unsubscribe(this);
      _subscribedRoute = route;
      appBannerRouteObserver.subscribe(this, route);
    }
  }

  @override
  void didUpdateWidget(covariant AppBannerAdWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.connectivityService != widget.connectivityService) {
      _subscribeConnectivity();
    }
    if (oldWidget.adService != widget.adService && !_isLoaded && !_isLoading) {
      _retryCount = 0;
      _retryTimer?.cancel();
      _loadBannerAd();
    }
  }

  @override
  void didPush() {
    _isRouteVisible = true;
  }

  @override
  void didPushNext() {
    _isRouteVisible = false;
    _retryTimer?.cancel();
  }

  @override
  void didPopNext() {
    _isRouteVisible = true;
    if (!mounted) return;
    if (_isLoaded && _isBannerExpired) {
      _clearLoadedBanner();
    }
    if (!_isLoaded && !_isLoading) {
      _retryCount = 0;
      _retryTimer?.cancel();
      _loadBannerAd();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _isAppForeground = false;
      _retryTimer?.cancel();
      return;
    }

    if (state == AppLifecycleState.resumed) {
      _isAppForeground = true;
      if (_isLoaded && _isBannerExpired) {
        _clearLoadedBanner();
      }
      if (!_isLoaded && !_isLoading && _isRouteVisible) {
        _retryCount = 0;
        _retryTimer?.cancel();
        _loadBannerAd();
      }
    }
  }

  void _clearLoadedBanner() {
    final existing = _bannerAd;
    setState(() {
      _bannerAd = null;
      _bannerLoadedAt = null;
      _isLoaded = false;
      _loggedRenderedAd = null;
    });
    if (existing != null) {
      debugPrint('[AppBannerAdWidget] Disposing BannerAd (reason: expired/reset, unit: ${existing.adUnitId}).');
      existing.dispose();
    }
  }

  @override
  void dispose() {
    appBannerRouteObserver.unsubscribe(this);
    _subscribedRoute = null;
    WidgetsBinding.instance.removeObserver(this);
    _connectivitySub?.cancel();
    _connectivitySub = null;
    _retryTimer?.cancel();
    _loadWatchdogTimer?.cancel();
    if (_inFlightBannerAd != null) {
      debugPrint('[AppBannerAdWidget] Disposing in-flight BannerAd (reason: widget_dispose, unit: ${_inFlightBannerAd!.adUnitId}).');
      _inFlightBannerAd!.dispose();
      _inFlightBannerAd = null;
    }
    if (_bannerAd != null) {
      debugPrint('[AppBannerAdWidget] Disposing BannerAd (reason: widget_dispose, unit: ${_bannerAd!.adUnitId}).');
      _bannerAd!.dispose();
      _bannerAd = null;
    }
    _bannerLoadedAt = null;
    _loggedRenderedAd = null;
    super.dispose();
  }

  void _scheduleRetry({int? errorCode}) {
    if (!mounted || _isLoaded || !_isRouteVisible || !_isAppForeground || !_isNetworkAvailable) {
      return;
    }
    // Avoid infinite retries for permanent invalid request / missing App ID errors (codes 1 or 8).
    final int maxAllowed = (errorCode == 1 || errorCode == 8) ? 1 : _maxRetries;
    if (_retryCount >= maxAllowed) return;
    _retryCount++;
    final idx = (_retryCount - 1).clamp(0, _retryDelaysSeconds.length - 1);
    final delaySeconds = _retryDelaysSeconds[idx];
    _retryTimer?.cancel();
    debugPrint(
      '[AppBannerAdWidget] Scheduling banner retry $_retryCount/$maxAllowed in ${delaySeconds}s.',
    );
    _retryTimer = Timer(Duration(seconds: delaySeconds), () {
      if (mounted && !_isLoaded && _isRouteVisible && _isAppForeground && _isNetworkAvailable) {
        _loadBannerAd();
      }
    });
  }

  void _startLoadWatchdog(String adUnitId) {
    _loadWatchdogTimer?.cancel();
    _loadWatchdogTimer = Timer(_loadWatchdogDuration, () {
      if (!mounted || !_isLoading || _isLoaded) return;
      debugPrint(
        '[AppBannerAdWidget] Banner load watchdog elapsed (20s) for $adUnitId. Resetting state.',
      );
      _inFlightBannerAd?.dispose();
      _inFlightBannerAd = null;
      setState(() {
        _isLoading = false;
        _isLoaded = false;
      });
      _scheduleRetry();
    });
  }

  Future<void> _loadBannerAd() async {
    final adService = _effectiveAdService;
    if (!adService.isAdsEnabled || kIsWeb) {
      return;
    }

    final bool isCurrentRoute = ModalRoute.of(context)?.isCurrent ?? true;
    if (!_isRouteVisible || !_isAppForeground) {
      return;
    }
    if (!isCurrentRoute) {
      // During transition animations or closing overlay dialogs, retry briefly instead of dropping silently.
      if (!(_retryTimer?.isActive ?? false)) {
        _retryTimer = Timer(const Duration(milliseconds: 500), () {
          if (mounted && !_isLoaded && _isRouteVisible && _isAppForeground) {
            _loadBannerAd();
          }
        });
      }
      return;
    }

    if (_isLoading || _isLoaded || (_retryTimer?.isActive ?? false)) return;
    _isLoading = true;
    final unitId = adService.bannerAdUnitId;
    _startLoadWatchdog(unitId);

    try {
      await adService.initialize();
      if (!mounted || !_isRouteVisible || !_isAppForeground) {
        _loadWatchdogTimer?.cancel();
        _isLoading = false;
        return;
      }

      // Refresh connectivity state without blocking initial load on carrier ROMs where
      // ConnectivityManager may lag behind real socket readiness.
      _isNetworkAvailable = await _effectiveConnectivity.isConnected();
      if (!mounted || !_isRouteVisible || !_isAppForeground) {
        _loadWatchdogTimer?.cancel();
        _isLoading = false;
        return;
      }

      final mediaWidth = MediaQuery.sizeOf(context).width;
      final measured = _measuredAvailableWidth;
      final fallbackSafeWidth = math.max(280.0, mediaWidth - 40.0);
      final rawWidth = widget.customWidth ??
          (measured != null && measured.isFinite && measured > 0
              ? math.min(measured, mediaWidth)
              : fallbackSafeWidth);
      // Subtract 2px for the outer 1px border so AdWidget gets unclipped container space.
      final int maxFittingWidth = (rawWidth - 2).floor();
      final int targetWidth = maxFittingWidth.clamp(280, 1200);

      AdSize adSize = AdSize.banner;
      try {
        final adaptive = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(targetWidth);
        if (adaptive != null &&
            adaptive.width > 0 &&
            adaptive.height > 0 &&
            adaptive.width <= targetWidth) {
          adSize = adaptive;
        }
      } catch (e) {
        debugPrint('[AppBannerAdWidget] Adaptive size calculation fallback to standard banner: $e');
      }

      if (!mounted || !_isRouteVisible || !_isAppForeground) {
        _loadWatchdogTimer?.cancel();
        _isLoading = false;
        return;
      }

      final routeName = ModalRoute.of(context)?.settings.name ?? 'active_route';
      debugPrint(
        '[AppBannerAdWidget] Requesting banner ad (unit: $unitId, width: $targetWidth, adSize: ${adSize.width}x${adSize.height}, route: $routeName)',
      );

      final ad = BannerAd(
        adUnitId: unitId,
        size: adSize,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (Ad ad) {
            _loadWatchdogTimer?.cancel();
            final banner = ad as BannerAd;
            if (!mounted) {
              banner.dispose();
              return;
            }
            _inFlightBannerAd = null;
            _retryTimer?.cancel();
            debugPrint(
              '[AppBannerAdWidget] Adaptive Banner Ad loaded successfully: ${banner.size.width}x${banner.size.height} (unit: $unitId, responseId: ${banner.responseInfo?.responseId}, adapter: ${banner.responseInfo?.mediationAdapterClassName})',
            );
            final previous = _bannerAd;
            setState(() {
              _bannerAd = banner;
              _bannerLoadedAt = DateTime.now();
              _isLoaded = true;
              _isLoading = false;
              _retryCount = 0;
            });
            if (previous != null && !identical(previous, banner)) {
              debugPrint(
                '[AppBannerAdWidget] Disposing previous BannerAd (reason: replaced, unit: ${previous.adUnitId}).',
              );
              previous.dispose();
            }
          },
          onAdFailedToLoad: (ad, LoadAdError error) {
            _loadWatchdogTimer?.cancel();
            final hint = AppBannerAdWidget.diagnoseLoadError(error);
            debugPrint(
              '[AppBannerAdWidget] Banner ad failed to load (unit: $unitId): code=${error.code}, domain=${error.domain}, message=${error.message}, hint=$hint',
            );
            _inFlightBannerAd = null;
            ad.dispose();
            if (mounted) {
              setState(() {
                _bannerAd = null;
                _bannerLoadedAt = null;
                _isLoaded = false;
                _isLoading = false;
              });
              _scheduleRetry(errorCode: error.code);
            }
          },
          onAdOpened: (ad) => debugPrint('[AppBannerAdWidget] Banner ad opened by user.'),
          onAdClosed: (ad) => debugPrint('[AppBannerAdWidget] Banner ad closed.'),
          onAdImpression: (ad) => debugPrint('[AppBannerAdWidget] Banner ad impression recorded.'),
        ),
      );

      _inFlightBannerAd = ad;
      await ad.load();
    } catch (e) {
      _loadWatchdogTimer?.cancel();
      debugPrint('[AppBannerAdWidget] Exception loading banner ad: $e');
      _inFlightBannerAd?.dispose();
      _inFlightBannerAd = null;
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoaded = false;
        });
        _scheduleRetry();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.hasBoundedWidth && constraints.maxWidth > 0) {
          _measuredAvailableWidth = constraints.maxWidth;
        }

        if (!_isLoaded ||
            _bannerAd == null ||
            _bannerAd!.size.width <= 0 ||
            _bannerAd!.size.height <= 0) {
          return const SizedBox.shrink();
        }

        final adWidth = _bannerAd!.size.width.toDouble();
        final adHeight = _bannerAd!.size.height.toDouble();
        if (!identical(_loggedRenderedAd, _bannerAd)) {
          _loggedRenderedAd = _bannerAd;
          debugPrint(
            '[AppBannerAdWidget] Rendering banner AdWidget (${adWidth.toInt()}x${adHeight.toInt()}, unit: ${_bannerAd!.adUnitId}).',
          );
        }

        return Container(
          margin: widget.margin ?? const EdgeInsets.symmetric(vertical: 12),
          padding: widget.padding,
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                margin: const EdgeInsets.only(bottom: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF091736),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFF1B366B), width: 0.8),
                ),
                child: Text(
                  'ADVERTISEMENT',
                  style: GoogleFonts.poppins(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF6B82A8),
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              Container(
                width: adWidth + 2,
                height: adHeight + 2,
                decoration: BoxDecoration(
                  color: const Color(0xFF040A1A),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF1B366B), width: 1.0),
                ),
                // Avoid ClipRRect around PlatformView (AdWidget) to prevent blank GPU frames
                // on physical Android devices.
                child: SizedBox(
                  width: adWidth,
                  height: adHeight,
                  child: AdWidget(
                    key: ValueKey(_bannerAd),
                    ad: _bannerAd!,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
