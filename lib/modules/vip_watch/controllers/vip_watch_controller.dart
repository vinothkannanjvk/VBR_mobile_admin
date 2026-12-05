import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/services/ad_service.dart';
import '../../../core/services/session_service.dart';
import '../../../core/widgets/country_flag.dart';
import '../../../data/models/admin_model.dart';
import '../../../data/repositories/admin_repository.dart';
import '../../../data/repositories/prediction_repository.dart';
import '../../admin/controllers/admin_controller.dart';

class VipSegmentData {
  final String id;
  final String title;
  final String shortLabel;
  final CountryType country;
  final List<String> numbers4D;
  final List<String> numbers3D;
  final String todayFocus;

  const VipSegmentData({
    required this.id,
    required this.title,
    required this.shortLabel,
    required this.country,
    required this.numbers4D,
    required this.numbers3D,
    this.todayFocus = '',
  });

  VipSegmentData copyWith({
    String? id,
    String? title,
    String? shortLabel,
    CountryType? country,
    List<String>? numbers4D,
    List<String>? numbers3D,
    String? todayFocus,
  }) {
    return VipSegmentData(
      id: id ?? this.id,
      title: title ?? this.title,
      shortLabel: shortLabel ?? this.shortLabel,
      country: country ?? this.country,
      numbers4D: numbers4D ?? this.numbers4D,
      numbers3D: numbers3D ?? this.numbers3D,
      todayFocus: todayFocus ?? this.todayFocus,
    );
  }
}

class VipWatchController extends GetxController with WidgetsBindingObserver {
  final PredictionRepository repository;
  final IAdminRepository? adminRepository;
  final IAdService adService;
  final RxBool isNavigating = false.obs;

  VipWatchController({
    required this.repository,
    this.adminRepository,
    IAdService? adService,
  }) : adService = adService ??
            (Get.isRegistered<IAdService>()
                ? Get.find<IAdService>()
                : (Get.isRegistered<AdService>() ? Get.find<AdService>() : AdService()));

  // Selected Country state
  final Rx<CountryType> selectedCountry = CountryType.malaysia.obs;
  final RxString countryName = 'Malaysia'.obs;

  // Segment filter (for Malaysia: 'all', 'mpt', 'daily_draw', 'east_malaysia')
  final RxString selectedSegment = 'all'.obs;

  // Number type filter ('All', '4D', '3D')
  final RxString selectedType = 'All'.obs;

  // Loading & Error states
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();
  Timer? _autoRefreshTimer;
  int _loadGeneration = 0;

  // Reactive Today Focus Number and Date caches by segment for live API/Admin sync
  final RxMap<String, String> todayFocusBySegment = <String, String>{}.obs;
  final RxMap<String, String> vipDateBySegment = <String, String>{}.obs;
  final RxMap<String, String> predictionDateBySegment = <String, String>{}.obs;

  // Segments dataset
  final RxList<VipSegmentData> allSegments = <VipSegmentData>[].obs;

  bool get hasData {
    if (selectedCountry.value == CountryType.india) {
      return indiaVipAllBoard.value.isNotEmpty ||
          indiaVipAbc.value.isNotEmpty ||
          indiaVipAbAcBc.value.isNotEmpty ||
          indiaVip4D.value.isNotEmpty;
    }
    return todayFocusNumber.isNotEmpty;
  }

  /// Segment key for currently active view
  String get currentSegmentKey {
    if (selectedCountry.value == CountryType.singapore) return 'singapore_pools';
    if (selectedCountry.value == CountryType.india) return 'kerala_dear';
    if (selectedSegment.value == 'daily_draw') return 'daily_draw';
    if (selectedSegment.value == 'east_malaysia') return 'east_malaysia';
    return 'mpt';
  }

  /// Date string resolved dynamically from the Admin Panel / Backend API
  String get date {
    final seg = currentSegmentKey;
    final vipDate = vipDateBySegment[seg];
    if (vipDate != null && vipDate.isNotEmpty) return vipDate;
    final predMapDate = predictionDateBySegment[seg];
    if (predMapDate != null && predMapDate.isNotEmpty) return predMapDate;
    try {
      final predDate = repository.getPredictionBySegment(seg).date;
      if (predDate.isNotEmpty) return predDate;
    } catch (_) {}
    return '';
  }

  void setDateForSegment(String segment, String dateStr) {
    final clean = dateStr.trim();
    if (clean.isEmpty) return;
    vipDateBySegment[segment] = clean;
    predictionDateBySegment[segment] = clean;
  }

  /// Dynamic segment display name shown directly below the Malaysia heading
  String get segmentDisplayName {
    if (selectedCountry.value != CountryType.malaysia) {
      if (selectedCountry.value == CountryType.singapore) return 'Singapore Pools';
      return 'Kerala Dear';
    }
    switch (selectedSegment.value) {
      case 'daily_draw':
        return 'Daily Draw Grand Dragon / 9 Lotto';
      case 'east_malaysia':
        return 'Sabah 88, Sarawak, Sandakan';
      case 'mpt':
      case 'all':
      default:
        return 'Magnum, Da Ma Cai, Sports Toto, MPT';
    }
  }

  /// Short label for Today Focus badge
  String get todayFocusLabel {
    if (selectedCountry.value != CountryType.malaysia) {
      if (selectedCountry.value == CountryType.singapore) return 'Singapore Pools';
      return 'Kerala Dear';
    }
    switch (selectedSegment.value) {
      case 'daily_draw':
        return 'Grand Dragon / 9 Lotto';
      case 'east_malaysia':
        return 'Sabah 88 / Sarawak / Sandakan';
      case 'mpt':
      case 'all':
      default:
        return 'MPT';
    }
  }

  /// Today Focus Number dynamically resolved
  String get todayFocusNumber {
    final segKey = currentSegmentKey;
    if (todayFocusBySegment.containsKey(segKey) && todayFocusBySegment[segKey]!.isNotEmpty) {
      return todayFocusBySegment[segKey]!;
    }
    switch (selectedCountry.value) {
      case CountryType.singapore:
        return repository.getSingaporePoolPrediction().todayFocus;
      case CountryType.india:
        return repository.getKeralaPrediction().todayFocus;
      case CountryType.malaysia:
        if (selectedSegment.value == 'daily_draw') {
          return repository.getDailyDrawPrediction().todayFocus;
        } else if (selectedSegment.value == 'east_malaysia') {
          return repository.getEastMalaysiaPrediction().todayFocus;
        }
        return repository.getMptPrediction().todayFocus;
    }
  }

  void setTodayFocusForSegment(String segment, String focus) {
    todayFocusBySegment[segment] = focus;
    final idx = allSegments.indexWhere((s) => s.id == segment);
    if (idx >= 0) {
      allSegments[idx] = allSegments[idx].copyWith(todayFocus: focus);
    }
  }

  /// Monthly Follow Number
  String get monthlyFollowNumber {
    switch (selectedCountry.value) {
      case CountryType.singapore:
        return repository.getSingaporePoolPrediction().todayFocus;
      case CountryType.india:
        return repository.getKeralaPrediction().todayFocus;
      case CountryType.malaysia:
        return repository.getMptPrediction().todayFocus;
    }
  }

  /// India VIP specific targets (loaded dynamically from backend)
  final RxString indiaVipAllBoard = ''.obs;
  final RxString indiaVipAbc = ''.obs;
  final RxString indiaVipAbAcBc = ''.obs;
  final RxString indiaVip4D = ''.obs;

  String get indiaAllBoard => indiaVipAllBoard.value;
  String get indiaAbc => indiaVipAbc.value;
  String get indiaAbAcBc => indiaVipAbAcBc.value;
  String get india4D => indiaVip4D.value;

  String get indiaVipDate => date;

  void setIndiaVipNumbers({
    String? allBoard,
    String? abc,
    String? abAcBc,
    String? d4,
  }) {
    if (allBoard != null) indiaVipAllBoard.value = allBoard;
    if (abc != null) indiaVipAbc.value = abc;
    if (abAcBc != null) indiaVipAbAcBc.value = abAcBc;
    if (d4 != null) indiaVip4D.value = d4;
  }

  /// Displays Google AdMob advertisement before navigating to Monthly and Weekly Follow Number
  void goToMonthlyFollow() {
    if (isNavigating.value) return;
    isNavigating.value = true;

    if (Get.isRegistered<SessionService>()) {
      Get.find<SessionService>().updateSelectedSegment(selectedSegment.value);
    }

    adService.showInterstitialAd(
      onComplete: () {
        isNavigating.value = false;
        Get.toNamed(
          AppRoutes.monthlyFollow,
          arguments: {
            'country': countryName.value,
            'countryType': selectedCountry.value,
            'segment': selectedSegment.value,
            'segmentName': segmentDisplayName,
          },
        );
        adService.loadInterstitialAd();
      },
    );
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    resolveCountryFromNavigation();
    if (!Get.testMode && repository.provider.apiService != null) {
      _autoRefreshTimer = Timer.periodic(
        const Duration(seconds: 8),
        (_) => loadVipData(silent: true),
      );
    }
  }

  @override
  void onReady() {
    super.onReady();
    syncFromNavigationArguments();
  }

  /// Syncs active country and segment whenever navigating back to VIP Watch.
  void syncFromNavigationArguments({dynamic args, Map<String, String?>? parameters}) {
    resolveCountryFromNavigation(explicitArgs: args, explicitParams: parameters);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      loadVipData(force: true);
    }
  }

  @override
  void onClose() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = null;
    WidgetsBinding.instance.removeObserver(this);
    isNavigating.value = false;
    super.onClose();
  }

  CountryType _parseCountry(String countryStr) {
    final lower = countryStr.toLowerCase().trim();
    if (lower.contains('singapore')) return CountryType.singapore;
    if (lower.contains('india') || lower.contains('kerala')) return CountryType.india;
    return CountryType.malaysia;
  }

  String _normalizeSegmentForCountry(CountryType country, String? rawSeg) {
    if (country == CountryType.singapore) return 'singapore_pools';
    if (country == CountryType.india) return 'kerala_dear';
    final seg = (rawSeg ?? '').trim().toLowerCase();
    if (seg == 'daily_draw' || seg == 'east_malaysia' || seg == 'mpt') {
      return seg;
    }
    final existing = selectedSegment.value.trim().toLowerCase();
    if (existing == 'daily_draw' || existing == 'east_malaysia' || existing == 'mpt') {
      return existing;
    }
    return 'mpt';
  }

  void _applyCountry(CountryType country) {
    selectedCountry.value = country;
    switch (country) {
      case CountryType.malaysia:
        countryName.value = 'Malaysia';
        break;
      case CountryType.singapore:
        countryName.value = 'Singapore';
        break;
      case CountryType.india:
        countryName.value = 'India';
        break;
    }
  }

  /// Resolves the selected country and segment dynamically from GetX navigation
  /// arguments, parameters, or global SessionService before fetching VIP data.
  void resolveCountryFromNavigation({dynamic explicitArgs, Map<String, String?>? explicitParams}) {
    CountryType? resolvedCountry;
    String? resolvedSegment;

    // 1. Check Get.arguments
    final args = explicitArgs ?? Get.arguments;
    if (args != null) {
      if (args is CountryType) {
        resolvedCountry = args;
      } else if (args is String) {
        resolvedCountry = _parseCountry(args);
      } else if (args is Map) {
        if (args['country'] != null) {
          resolvedCountry = _parseCountry(args['country'].toString());
        } else if (args['countryType'] is CountryType) {
          resolvedCountry = args['countryType'] as CountryType;
        } else if (args['countryName'] != null) {
          resolvedCountry = _parseCountry(args['countryName'].toString());
        }
        if (args['segment'] != null) {
          resolvedSegment = args['segment'].toString();
        }
        if (args['type'] != null) {
          selectedType.value = args['type'].toString();
        }
      }
    }

    // 2. Check Get.parameters
    final params = explicitParams ?? Get.parameters;
    if (params.containsKey('country') && params['country'] != null) {
      resolvedCountry = _parseCountry(params['country']!);
    }
    if (params.containsKey('segment') && params['segment'] != null) {
      resolvedSegment = params['segment']!;
    }

    // 3. Check SessionService fallback only when explicit navigation arguments omitted it
    if (Get.isRegistered<SessionService>()) {
      final session = Get.find<SessionService>();
      final saved = session.selectedCountry.value;
      final savedSeg = session.selectedSegment.value;
      if (resolvedCountry == null && saved != null && saved.isNotEmpty) {
        resolvedCountry = _parseCountry(saved);
      }
      if ((resolvedSegment == null || resolvedSegment.isEmpty) && savedSeg != null && savedSeg.isNotEmpty) {
        resolvedSegment = savedSeg;
      }
    }

    final finalCountry = resolvedCountry ?? CountryType.malaysia;
    _applyCountry(finalCountry);
    selectedSegment.value = _normalizeSegmentForCountry(finalCountry, resolvedSegment);
    loadVipData(force: true);
  }

  void setCountry(CountryType country) {
    _applyCountry(country);
    selectedSegment.value = _normalizeSegmentForCountry(country, selectedSegment.value);
    loadVipData(force: true);
  }

  void setCountryFromString(String countryStr) {
    setCountry(_parseCountry(countryStr));
  }

  void setSegment(String segment) {
    selectedSegment.value = segment;
    loadVipData(force: true);
  }

  void setNumberType(String type) {
    selectedType.value = type;
  }

  Future<void> refreshVipData() async {
    await loadVipData(force: true);
  }

  Future<void> loadVipData({bool force = false, bool silent = false}) async {
    if (isLoading.value && (!force || silent)) return;
    final gen = ++_loadGeneration;
    if (!silent) {
      isLoading.value = true;
      errorMessage.value = null;
    }

    try {
      // 1. Hydrate from cached VIP items first (instant render before network completes)
      for (final segKey in const ['mpt', 'daily_draw', 'east_malaysia', 'singapore_pools', 'kerala_dear']) {
        final cachedVip = repository.getVipItemForSegment(segKey);
        if (cachedVip != null) {
          final focus = (cachedVip.todayFocus != null && cachedVip.todayFocus!.trim().isNotEmpty)
              ? cachedVip.todayFocus!.trim()
              : (cachedVip.numbers.isNotEmpty ? cachedVip.numbers.join(', ') : '');
          if (focus.isNotEmpty && (todayFocusBySegment[segKey]?.isEmpty ?? true)) {
            todayFocusBySegment[segKey] = focus;
          }
          if (cachedVip.date.trim().isNotEmpty && (vipDateBySegment[segKey]?.isEmpty ?? true)) {
            vipDateBySegment[segKey] = cachedVip.date.trim();
          }
          if (segKey == 'kerala_dear') {
            if (indiaVipAllBoard.value.isEmpty && cachedVip.allBoard != null && cachedVip.allBoard!.isNotEmpty) {
              indiaVipAllBoard.value = cachedVip.allBoard!;
            }
            if (indiaVipAbc.value.isEmpty && cachedVip.abc != null && cachedVip.abc!.isNotEmpty) {
              indiaVipAbc.value = cachedVip.abc!;
            }
            if (indiaVipAbAcBc.value.isEmpty && cachedVip.abAcBc != null && cachedVip.abAcBc!.isNotEmpty) {
              indiaVipAbAcBc.value = cachedVip.abAcBc!;
            }
            if (indiaVip4D.value.isEmpty && cachedVip.d4 != null && cachedVip.d4!.isNotEmpty) {
              indiaVip4D.value = cachedVip.d4!;
            }
          }
        }
      }

      // Prediction date & fallback focus (only fill when VIP focus/date is still empty)
      final mptPred = repository.getMptPrediction();
      final dailyPred = repository.getDailyDrawPrediction();
      final eastPred = repository.getEastMalaysiaPrediction();
      final sgPred = repository.getSingaporePoolPrediction();
      final inPred = repository.getKeralaPrediction();

      if ((todayFocusBySegment['mpt']?.isEmpty ?? true) && mptPred.todayFocus.isNotEmpty) {
        todayFocusBySegment['mpt'] = mptPred.todayFocus;
      }
      if ((todayFocusBySegment['daily_draw']?.isEmpty ?? true) && dailyPred.todayFocus.isNotEmpty) {
        todayFocusBySegment['daily_draw'] = dailyPred.todayFocus;
      }
      if ((todayFocusBySegment['east_malaysia']?.isEmpty ?? true) && eastPred.todayFocus.isNotEmpty) {
        todayFocusBySegment['east_malaysia'] = eastPred.todayFocus;
      }
      if ((todayFocusBySegment['singapore_pools']?.isEmpty ?? true) && sgPred.todayFocus.isNotEmpty) {
        todayFocusBySegment['singapore_pools'] = sgPred.todayFocus;
      }
      if ((todayFocusBySegment['kerala_dear']?.isEmpty ?? true) && inPred.todayFocus.isNotEmpty) {
        todayFocusBySegment['kerala_dear'] = inPred.todayFocus;
      }

      if (mptPred.date.isNotEmpty) predictionDateBySegment['mpt'] = mptPred.date;
      if (dailyPred.date.isNotEmpty) predictionDateBySegment['daily_draw'] = dailyPred.date;
      if (eastPred.date.isNotEmpty) predictionDateBySegment['east_malaysia'] = eastPred.date;
      if (sgPred.date.isNotEmpty) predictionDateBySegment['singapore_pools'] = sgPred.date;
      if (inPred.date.isNotEmpty) predictionDateBySegment['kerala_dear'] = inPred.date;

      // Check if live AdminController is registered in-process (unit tests / hybrid mode)
      Map<String, List<String>>? adminVipStore;
      if (Get.isRegistered<AdminController>()) {
        final adminCtrl = Get.find<AdminController>();
        adminVipStore = adminCtrl.vipStoreBySegmentAndType;
      }

      List<String> mpt4D = adminVipStore?['Malaysia_mpt_4D'] ?? const [];
      List<String> mpt3D = adminVipStore?['Malaysia_mpt_3D'] ?? const [];
      List<String> daily4D = adminVipStore?['Malaysia_daily_draw_4D'] ?? const [];
      List<String> daily3D = adminVipStore?['Malaysia_daily_draw_3D'] ?? const [];
      List<String> east4D = adminVipStore?['Malaysia_east_malaysia_4D'] ?? const [];
      List<String> east3D = adminVipStore?['Malaysia_east_malaysia_3D'] ?? const [];
      List<String> sg4D = adminVipStore?['Singapore_singapore_pools_4D'] ?? adminVipStore?['Singapore_4D'] ?? const [];
      List<String> sg3D = adminVipStore?['Singapore_singapore_pools_3D'] ?? adminVipStore?['Singapore_3D'] ?? const [];
      List<String> in4D = adminVipStore?['India_kerala_dear_4D'] ?? adminVipStore?['India_4D'] ?? const [];
      List<String> in3D = adminVipStore?['India_kerala_dear_3D'] ?? adminVipStore?['India_3D'] ?? const [];

      if (adminVipStore?['India_AllBoard']?.isNotEmpty == true) {
        indiaVipAllBoard.value = adminVipStore!['India_AllBoard']!.first;
      }
      if (adminVipStore?['India_3D']?.isNotEmpty == true) {
        indiaVipAbc.value = adminVipStore!['India_3D']!.first;
      }
      if (adminVipStore?['India_AB_AC_BC']?.isNotEmpty == true) {
        indiaVipAbAcBc.value = adminVipStore!['India_AB_AC_BC']!.first;
      }
      if (adminVipStore?['India_4D']?.isNotEmpty == true) {
        indiaVip4D.value = adminVipStore!['India_4D']!.first;
      }

      // 2. Fetch live data from public backend API whenever ApiService is wired.
      // Use PredictionRepository.fetchVipNumbers() (/api/v1/vip) rather than
      // AdminRepository.getVipNumbers() (/api/v1/admin/vip) because mobile users
      // do not hold an admin JWT token and would fail with 401 and keep stale data.
      List<AdminVipItem> vips = [];
      if (repository.provider.apiService != null) {
        final activeSeg = currentSegmentKey;
        final results = await Future.wait<dynamic>([
          repository.fetchVipNumbers(),
          repository.fetchAndSyncPrediction(activeSeg).catchError((_) => null),
        ]);
        if (gen != _loadGeneration) return;
        vips = results[0] as List<AdminVipItem>;
        final syncedPred = results[1];
        if (syncedPred != null && syncedPred.date.toString().trim().isNotEmpty) {
          predictionDateBySegment[activeSeg] = syncedPred.date.toString().trim();
        }
      } else if (adminRepository != null) {
        vips = await adminRepository!.getVipNumbers();
      } else {
        vips = await repository.fetchVipNumbers();
      }

      final seenSegments = <String>{};
      final seenDateSegments = <String>{};
      bool seenIndia = false;
      for (final v in vips) {
        final cLower = v.country.toLowerCase();
        final seg = v.segment ??
            (cLower.contains('singapore')
                ? 'singapore_pools'
                : (cLower.contains('india') ? 'kerala_dear' : 'mpt'));
        final focus = (v.todayFocus != null && v.todayFocus!.trim().isNotEmpty)
            ? v.todayFocus!.trim()
            : (v.numbers.isNotEmpty ? v.numbers.join(', ') : null);
        if (focus != null && focus.isNotEmpty && !seenSegments.contains(seg)) {
          seenSegments.add(seg);
          todayFocusBySegment[seg] = focus;
        }
        if (v.date.trim().isNotEmpty && !seenDateSegments.contains(seg)) {
          seenDateSegments.add(seg);
          vipDateBySegment[seg] = v.date.trim();
        }
        if (v.numbers.isNotEmpty || v.numbers3D.isNotEmpty) {
          final list4d = v.type == '3D' ? const <String>[] : v.numbers;
          final list3d = v.numbers3D.isNotEmpty
              ? v.numbers3D
              : (v.type == '3D' ? v.numbers : const <String>[]);
          if (seg == 'mpt') {
            if (list4d.isNotEmpty) mpt4D = list4d;
            if (list3d.isNotEmpty) mpt3D = list3d;
          } else if (seg == 'daily_draw') {
            if (list4d.isNotEmpty) daily4D = list4d;
            if (list3d.isNotEmpty) daily3D = list3d;
          } else if (seg == 'east_malaysia') {
            if (list4d.isNotEmpty) east4D = list4d;
            if (list3d.isNotEmpty) east3D = list3d;
          } else if (seg == 'singapore_pools') {
            if (list4d.isNotEmpty) sg4D = list4d;
            if (list3d.isNotEmpty) sg3D = list3d;
          } else if (seg == 'kerala_dear' || seg == 'india_kerala') {
            if (list4d.isNotEmpty) in4D = list4d;
            if (list3d.isNotEmpty) in3D = list3d;
          }
        }
        if ((cLower.contains('india') || seg == 'kerala_dear' || seg == 'india_kerala') && !seenIndia) {
          seenIndia = true;
          final allB = (v.allBoard != null && v.allBoard!.isNotEmpty)
              ? v.allBoard!
              : (v.numbers.isNotEmpty ? v.numbers[0] : '');
          final abcVal = (v.abc != null && v.abc!.isNotEmpty)
              ? v.abc!
              : (v.numbers.length > 1 ? v.numbers[1] : '');
          final abVal = (v.abAcBc != null && v.abAcBc!.isNotEmpty)
              ? v.abAcBc!
              : (v.numbers.length > 2 ? v.numbers[2] : '');
          final d4Val = (v.d4 != null && v.d4!.isNotEmpty)
              ? v.d4!
              : (v.numbers.length > 3 ? v.numbers[3] : (v.todayFocus ?? ''));
          if (allB.isNotEmpty) indiaVipAllBoard.value = allB;
          if (abcVal.isNotEmpty) indiaVipAbc.value = abcVal;
          if (abVal.isNotEmpty) indiaVipAbAcBc.value = abVal;
          if (d4Val.isNotEmpty) indiaVip4D.value = d4Val;
        }
      }

      _updateAllSegments(
        mpt4D: mpt4D,
        mpt3D: mpt3D,
        daily4D: daily4D,
        daily3D: daily3D,
        east4D: east4D,
        east3D: east3D,
        sg4D: sg4D,
        sg3D: sg3D,
        in4D: in4D,
        in3D: in3D,
      );
    } catch (_) {
      if (!silent || !hasData) {
        errorMessage.value = 'Unable to load VIP numbers. Please check your connection and try again.';
      }
    } finally {
      if (!silent && gen == _loadGeneration) {
        isLoading.value = false;
      }
    }
  }

  void _updateAllSegments({
    required List<String> mpt4D,
    required List<String> mpt3D,
    required List<String> daily4D,
    required List<String> daily3D,
    required List<String> east4D,
    required List<String> east3D,
    required List<String> sg4D,
    required List<String> sg3D,
    required List<String> in4D,
    required List<String> in3D,
  }) {
    allSegments.assignAll([
      VipSegmentData(
        id: 'mpt',
        title: 'Magnum, Da Ma Cai, Sports Toto, MPT',
        shortLabel: 'Segment 1 • MPT / Magnum / Toto',
        country: CountryType.malaysia,
        numbers4D: mpt4D,
        numbers3D: mpt3D,
        todayFocus: todayFocusBySegment['mpt'] ?? repository.getMptPrediction().todayFocus,
      ),
      VipSegmentData(
        id: 'daily_draw',
        title: 'Daily Draw Grand Dragon / 9 Lotto',
        shortLabel: 'Segment 2 • Grand Dragon / 9 Lotto',
        country: CountryType.malaysia,
        numbers4D: daily4D,
        numbers3D: daily3D,
        todayFocus: todayFocusBySegment['daily_draw'] ?? repository.getDailyDrawPrediction().todayFocus,
      ),
      VipSegmentData(
        id: 'east_malaysia',
        title: 'Sabah 88, Sarawak, Sandakan',
        shortLabel: 'Segment 3 • Sabah 88 / Sarawak / Sandakan',
        country: CountryType.malaysia,
        numbers4D: east4D,
        numbers3D: east3D,
        todayFocus: todayFocusBySegment['east_malaysia'] ?? repository.getEastMalaysiaPrediction().todayFocus,
      ),
      VipSegmentData(
        id: 'singapore_pools',
        title: 'Singapore Pools',
        shortLabel: 'Singapore 4D & Toto Target',
        country: CountryType.singapore,
        numbers4D: sg4D,
        numbers3D: sg3D,
        todayFocus: todayFocusBySegment['singapore_pools'] ?? repository.getSingaporePoolPrediction().todayFocus,
      ),
      VipSegmentData(
        id: 'kerala_dear',
        title: 'Kerala Dear Lottery',
        shortLabel: 'Kerala Dear Formula VIP',
        country: CountryType.india,
        numbers4D: in4D,
        numbers3D: in3D,
        todayFocus: todayFocusBySegment['kerala_dear'] ?? repository.getKeralaPrediction().todayFocus,
      ),
    ]);
  }

  /// Returns VIP segments for the selected country.
  /// If Malaysia and a specific segment is filtered, returns only that segment.
  List<VipSegmentData> get filteredSegments {
    final countryItems = allSegments.where((s) => s.country == selectedCountry.value).toList();
    if (selectedCountry.value == CountryType.malaysia && selectedSegment.value != 'all') {
      final specific = countryItems.where((s) => s.id == selectedSegment.value).toList();
      if (specific.isNotEmpty) return specific;
    }
    return countryItems;
  }

  /// Backward-compatible repository VIP numbers map.
  Map<CountryType, List<String>> get vipNumbers => repository.getVipNumbers();

  /// Helper modal dialog preserved for backward-compatibility.
  void showVipDialog(CountryType country, String countryName) {
    final numbers = repository.getVipNumbers()[country] ?? const <String>[];
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0F224D), Color(0xFF081329)],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.goldBorder, width: 1.8),
            boxShadow: [
              BoxShadow(
                color: AppColors.goldPrimary.withOpacity(0.3),
                blurRadius: 20,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CountryFlagBadge(country: country, size: 40, borderColor: AppColors.goldLight),
              const SizedBox(height: 12),
              Text(
                'VIP Formula Targets\n($countryName)',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.goldLight,
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: numbers.map((n) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF09142A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.goldBorder, width: 1.2),
                    ),
                    child: Text(
                      n,
                      style: GoogleFonts.rajdhani(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.goldPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
                ),
                onPressed: () => Get.back(),
                child: Text(
                  'CLOSE',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
