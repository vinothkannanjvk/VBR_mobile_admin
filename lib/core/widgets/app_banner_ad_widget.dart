import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../services/ad_service.dart';

/// Reusable Google AdMob Banner Ad Widget for Flutter Mobile.
///
/// Features:
/// - Supports Adaptive, Animated, and Video Banner creatives served by Google AdMob.
/// - Calculates adaptive banner size dynamically based on available screen width.
/// - Collapses to `SizedBox.shrink()` (0 height) when loading or if ad fails to load,
///   ensuring no blank or empty containers are displayed.
/// - Automatically disposes BannerAd resources on widget unmount to avoid memory leaks.
/// - Exponential backoff retry mechanism on network failure (up to 2 retries).
/// - Complies with Google AdMob placement policies (adds safe separation & "ADVERTISEMENT" badge).
/// - Safe on Web & Unit Test environments (instantly returns empty widget without native calls).
class AppBannerAdWidget extends StatefulWidget {
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final double? customWidth;
  final IAdService? adService;

  const AppBannerAdWidget({
    super.key,
    this.margin,
    this.padding,
    this.customWidth,
    this.adService,
  });

  @override
  State<AppBannerAdWidget> createState() => _AppBannerAdWidgetState();
}

class _AppBannerAdWidgetState extends State<AppBannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  bool _isLoading = false;
  int _retryCount = 0;
  static const int _maxRetries = 2;
  Timer? _retryTimer;

  IAdService get _effectiveAdService {
    if (widget.adService != null) return widget.adService!;
    if (Get.isRegistered<IAdService>()) return Get.find<IAdService>();
    if (Get.isRegistered<AdService>()) return Get.find<AdService>();
    return AdService();
  }

  @override
  void initState() {
    super.initState();
    // Defer loading to post-frame callback so MediaQuery and context dimensions are available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadBannerAd();
      }
    });
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    _bannerAd?.dispose();
    _bannerAd = null;
    super.dispose();
  }

  Future<void> _loadBannerAd() async {
    final adService = _effectiveAdService;
    // AdMob is not supported on Web or in headless test environments
    if (!adService.isAdsEnabled || kIsWeb) {
      return;
    }

    if (_isLoading || _isLoaded) return;
    _isLoading = true;

    try {
      final double screenWidth = widget.customWidth ?? MediaQuery.of(context).size.width;
      final int targetWidth = screenWidth.truncate() > 0 ? screenWidth.truncate() : 320;

      AdSize adSize = AdSize.banner;
      try {
        final adaptive = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(targetWidth);
        if (adaptive != null) {
          adSize = adaptive;
        }
      } catch (e) {
        debugPrint('[AppBannerAdWidget] Adaptive size calculation fallback to standard banner: $e');
      }

      if (!mounted) return;

      final ad = BannerAd(
        adUnitId: adService.bannerAdUnitId,
        size: adSize,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (Ad ad) {
            final banner = ad as BannerAd;
            debugPrint('[AppBannerAdWidget] Adaptive Banner Ad loaded successfully: ${banner.size}');
            if (mounted) {
              setState(() {
                _bannerAd = banner;
                _isLoaded = true;
                _isLoading = false;
                _retryCount = 0;
              });
            }
          },
          onAdFailedToLoad: (ad, LoadAdError error) {
            debugPrint(
              '[AppBannerAdWidget] Banner ad failed to load: code=${error.code}, message=${error.message}',
            );
            ad.dispose();
            if (mounted) {
              setState(() {
                _bannerAd = null;
                _isLoaded = false;
                _isLoading = false;
              });
              // Automatic retry with exponential backoff (e.g. 10s, 20s)
              if (_retryCount < _maxRetries) {
                _retryCount++;
                final delaySeconds = _retryCount * 10;
                _retryTimer = Timer(Duration(seconds: delaySeconds), () {
                  if (mounted && !_isLoaded) {
                    _loadBannerAd();
                  }
                });
              }
            }
          },
          onAdOpened: (ad) => debugPrint('[AppBannerAdWidget] Banner ad opened by user.'),
          onAdClosed: (ad) => debugPrint('[AppBannerAdWidget] Banner ad closed.'),
          onAdImpression: (ad) => debugPrint('[AppBannerAdWidget] Banner ad impression recorded.'),
        ),
      );

      await ad.load();
    } catch (e) {
      debugPrint('[AppBannerAdWidget] Exception loading banner ad: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoaded = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // If ad is not loaded or failed to load, avoid displaying unnecessary blank containers
    if (!_isLoaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: widget.margin ?? const EdgeInsets.symmetric(vertical: 12),
      padding: widget.padding,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Subtle sponsored tag complying with AdMob placement guidelines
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
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: _bannerAd!.size.width.toDouble(),
              height: _bannerAd!.size.height.toDouble(),
              decoration: BoxDecoration(
                color: const Color(0xFF040A1A),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF1B366B), width: 1.0),
              ),
              child: AdWidget(ad: _bannerAd!),
            ),
          ),
        ],
      ),
    );
  }
}
