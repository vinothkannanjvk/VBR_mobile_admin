import 'package:get/get.dart';
import '../../../core/services/session_service.dart';
import '../../../data/models/monthly_follow_model.dart';
import '../../../data/repositories/results_repository.dart';
import '../../admin/controllers/admin_controller.dart';

class MonthlyFollowController extends GetxController {
  final ResultsRepository repository;

  MonthlyFollowController({required this.repository});

  final RxString currentMonth = 'November 2026'.obs;
  late final RxList<MonthlyFollowModel> followNumbers;

  final RxString selectedCountry = 'Malaysia'.obs;
  final RxString selectedSegment = 'mpt'.obs;
  final RxString segmentDisplayName = 'Magnum, Da Ma Cai, Sports Toto, MPT'.obs;

  final RxString imageUrl = ''.obs;
  final RxBool hasImage = false.obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    followNumbers = repository.getMonthlyFollowNumbers().obs;
    resolveNavigationArguments();
    loadMonthlyFollowImage();
    _fetchRemoteFollowData();
  }

  Future<void> refreshMonthlyFollow() async {
    await _fetchRemoteFollowData(force: true);
  }

  Future<void> _fetchRemoteFollowData({bool force = false}) async {
    if (isLoading.value && !force) return;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final data = await repository.fetchMonthlyFollowData(
        segment: selectedSegment.value,
        country: formattedCountryName,
      );
      if (data != null) {
        if (data['numbers'] is List) {
          final list = (data['numbers'] as List)
              .map((e) => MonthlyFollowModel.fromJson(e as Map<String, dynamic>))
              .toList();
          followNumbers.assignAll(list);
        }
        if (data['month'] != null) {
          currentMonth.value = data['month'].toString();
        }
        loadMonthlyFollowImage();
      }
    } catch (_) {
      errorMessage.value = 'Unable to load Monthly Follow image. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onReady() {
    super.onReady();
    resolveNavigationArguments();
    loadMonthlyFollowImage();
  }

  String get formattedCountryName {
    final lower = selectedCountry.value.toLowerCase().trim();
    if (lower == 'singapore') return 'Singapore';
    if (lower == 'india' || lower == 'kerala') return 'India';
    return 'Malaysia';
  }

  void resolveNavigationArguments() {
    if (Get.arguments != null) {
      if (Get.arguments is Map) {
        final map = Get.arguments as Map;
        if (map['country'] != null) {
          selectedCountry.value = map['country'].toString();
        }
        if (map['segment'] != null) {
          selectedSegment.value = map['segment'].toString();
        }
        if (map['segmentName'] != null) {
          segmentDisplayName.value = map['segmentName'].toString();
        }
      } else if (Get.arguments is String) {
        selectedSegment.value = Get.arguments as String;
      }
    }
    if (Get.isRegistered<SessionService>()) {
      final session = Get.find<SessionService>();
      final savedCountry = session.selectedCountry.value;
      if (savedCountry != null && savedCountry.isNotEmpty && (Get.arguments == null || !(Get.arguments is Map && (Get.arguments as Map).containsKey('country')))) {
        selectedCountry.value = savedCountry;
      }
      final savedSegment = session.selectedSegment.value;
      if (savedSegment != null && savedSegment.isNotEmpty && (Get.arguments == null || !(Get.arguments is Map && (Get.arguments as Map).containsKey('segment')))) {
        selectedSegment.value = savedSegment;
      }
    }

    _updateSegmentDisplayNameIfNeeded();
  }

  void _updateSegmentDisplayNameIfNeeded() {
    final seg = selectedSegment.value.toLowerCase();
    if (seg.contains('daily_draw') || seg.contains('grand_dragon') || seg.contains('9_lotto')) {
      segmentDisplayName.value = 'Daily Draw Grand Dragon / 9 Lotto';
    } else if (seg.contains('east') || seg.contains('sabah') || seg.contains('sandakan')) {
      segmentDisplayName.value = 'Sabah 88, Sarawak, Sandakan';
    } else if (seg.contains('mpt') || seg.contains('magnum')) {
      segmentDisplayName.value = 'Magnum, Da Ma Cai, Sports Toto, MPT';
    } else if (seg.contains('singapore')) {
      segmentDisplayName.value = 'Singapore Pools';
    } else if (seg.contains('india') || seg.contains('kerala')) {
      segmentDisplayName.value = 'Kerala Dear Lottery';
    }
  }

  /// Dynamically loads the image uploaded through the admin panel based on the selected segment.
  void loadMonthlyFollowImage() {
    final seg = selectedSegment.value;
    final country = selectedCountry.value;

    final possibleKeys = <String>[
      '${country}_$seg',
      seg,
      'Malaysia_$seg',
      if (country.toLowerCase() == 'singapore') ...['Singapore', 'singapore_pools', 'Singapore_singapore_pools'],
      if (country.toLowerCase() == 'india') 'India',
    ];

    // 1. Check AdminController if active
    if (Get.isRegistered<AdminController>()) {
      final admin = Get.find<AdminController>();
      for (final k in possibleKeys) {
        final img = admin.getMonthlyFollowImageFor(k);
        if (img != null && img.isNotEmpty) {
          imageUrl.value = img;
          hasImage.value = true;
          return;
        }
      }
    }

    // 2. Check ResultsRepository
    for (final k in possibleKeys) {
      final img = repository.getMonthlyFollowImage(k);
      if (img != null && img.isNotEmpty) {
        imageUrl.value = img;
        hasImage.value = true;
        return;
      }
    }

    // 3. If Daily Draw has an image, Malaysia and Singapore segments can share it
    if (country.toLowerCase() != 'india') {
      final dailyDrawImg = (Get.isRegistered<AdminController>())
          ? Get.find<AdminController>().getMonthlyFollowImageFor('daily_draw')
          : repository.getMonthlyFollowImage('daily_draw');
      if (dailyDrawImg != null && dailyDrawImg.isNotEmpty) {
        imageUrl.value = dailyDrawImg;
        hasImage.value = true;
        return;
      }
    }

    // If no image has been uploaded for this segment/country, show clean empty state
    imageUrl.value = '';
    hasImage.value = false;
  }

  void previousMonth() {
    currentMonth.value = 'October 2026';
  }

  void nextMonth() {
    currentMonth.value = 'December 2026';
  }
}
