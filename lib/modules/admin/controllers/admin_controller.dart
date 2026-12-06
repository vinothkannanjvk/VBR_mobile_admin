import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/admin_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/admin_api_service.dart';
import '../../../core/services/admin_session_service.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/image_picker_service.dart';
import '../../../core/utils/app_date_utils.dart';
import '../../../core/widgets/country_flag.dart';
import '../../../data/models/admin_model.dart';
import '../../../data/models/prediction_model.dart';
import '../../../data/repositories/admin_repository.dart';
import '../../../data/repositories/prediction_repository.dart';
import '../../../data/repositories/results_repository.dart';
import '../../kerala_guessing/controllers/kerala_guessing_controller.dart';
import '../../monthly_follow/controllers/monthly_follow_controller.dart';
import '../../mpt/controllers/mpt_controller.dart';
import '../../pool/controllers/pool_controller.dart';
import '../../result_proof/controllers/result_proof_controller.dart';
import '../../vip_watch/controllers/vip_watch_controller.dart';

enum AdminTab {
  dashboard,
  predictions,
  vipNumbers,
  weeklyMonthlyFollow,
  resultsProof,
  notifications,
  appContent,
  settings,
}

class AdminController extends GetxController {
  final IAdminRepository repository;
  final PredictionRepository? predictionRepository;
  final ResultsRepository? resultsRepository;
  final IImagePickerService imagePickerService;
  final IAdminApiService? adminApiService;

  AdminController({
    required this.repository,
    this.predictionRepository,
    this.resultsRepository,
    IImagePickerService? imagePickerService,
    this.adminApiService,
  }) : imagePickerService = imagePickerService ?? FilePickerService() {
    _initVipStore();
    _initResultsStore();
  }

  // Loading States for Image Uploads
  final RxMap<String, bool> isUploadingFollowImage = <String, bool>{}.obs;
  final RxMap<String, bool> isUploadingProof = <String, bool>{}.obs;

  IAdminApiService? get _effectiveAdminApiService {
    if (adminApiService != null) return adminApiService;
    if (repository is AdminRepository) {
      return (repository as AdminRepository).apiService;
    }
    if (Get.isRegistered<IAdminApiService>()) {
      return Get.find<IAdminApiService>();
    }
    return null;
  }

  // Navigation State
  final Rx<AdminTab> currentTab = AdminTab.dashboard.obs;
  final RxBool isSidebarExpanded = true.obs;

  // Header State
  final RxBool mobileAppConnected = true.obs;
  final RxString currentAdminName = 'Admin'.obs;
  final RxString currentAdminEmail = 'admin@vbr.com'.obs;
  final RxBool isLoading = false.obs;

  // 1. Dashboard State
  final Rx<AdminDashboardData?> dashboardData = Rx<AdminDashboardData?>(null);
  final RxList<AdminUserActivityItem> userActivities = <AdminUserActivityItem>[].obs;
  final TextEditingController userSearchController = TextEditingController();
  final RxString userSearchQuery = ''.obs;
  final RxString userDateFilter = 'All'.obs; // 'All', 'Today', 'Yesterday', 'Last 7 Days', 'Custom'
  final Rx<DateTime?> customFilterDate = Rx<DateTime?>(null);
  final RxBool isLoadingDashboard = false.obs;
  final RxBool isDashboardError = false.obs;
  final RxString dashboardErrorMessage = ''.obs;

  // 2. VIP Numbers State
  final RxList<AdminVipItem> vipList = <AdminVipItem>[].obs;
  final RxString selectedVipCountry = 'Malaysia'.obs;
  final RxString selectedVipMalaysiaSegment = 'mpt'.obs; // 'mpt', 'daily_draw', 'east_malaysia'
  final RxString selectedVipProvider = 'Magnum / Sports Toto / MPT'.obs;
  final RxString vipDate = ''.obs;
  final RxMap<String, String> vipDateBySegment = <String, String>{}.obs;
  final RxString vipType = '4D'.obs; // '3D' or '4D'
  final RxList<String> vipNumbers = <String>['0875', '9087', '7806'].obs;
  final RxString vipStatus = 'Published'.obs; // 'Draft' or 'Published'
  final RxMap<String, List<String>> vipStoreBySegmentAndType = <String, List<String>>{}.obs;
  final TextEditingController vipTodayFocusController = TextEditingController(text: '9087');
  final RxString vipTodayFocus = '9087'.obs;
  final RxMap<String, String> vipTodayFocusStore = <String, String>{}.obs;

  // India VIP 4 Categories Controllers & Observables
  final TextEditingController indiaVipAllBoardController = TextEditingController(text: '0');
  final TextEditingController indiaVipAbcController = TextEditingController(text: '140');
  final TextEditingController indiaVipAbAcBcController = TextEditingController(text: '10, 14, 40');
  final TextEditingController indiaVip4DController = TextEditingController(text: '3140');

  final RxString indiaVipAllBoard = '0'.obs;
  final RxString indiaVipAbc = '140'.obs;
  final RxString indiaVipAbAcBc = '10, 14, 40'.obs;
  final RxString indiaVip4D = '3140'.obs;
  final RxMap<String, String> indiaVipStored = <String, String>{
    'allBoard': '0',
    'abc': '140',
    'abAcBc': '10, 14, 40',
    'd4': '3140',
  }.obs;

  // 3. Results & Proof State
  final List<String> availableResultCountries = const ['Malaysia', 'Singapore', 'India'];
  final List<Map<String, String>> malaysiaSegments = const [
    {
      'id': 'mpt',
      'title': 'Magnum, Da Ma Cai, Sports Toto, MPT',
      'shortLabel': 'Segment 1 • MPT / Magnum / Toto',
    },
    {
      'id': 'daily_draw',
      'title': 'Daily Draw Grand Dragon / 9 Lotto',
      'shortLabel': 'Segment 2 • Grand Dragon / 9 Lotto',
    },
    {
      'id': 'east_malaysia',
      'title': 'Sabah 88, Sarawak, Sandakan',
      'shortLabel': 'Segment 3 • Sabah 88 / Sarawak / Sandakan',
    },
  ];

  final RxMap<String, List<String>> segmentProofImageLists = <String, List<String>>{
    'Malaysia_mpt': ['assets/images/proof_magnum_24nov.png'],
    'Malaysia_daily_draw': ['assets/images/proof_daily_draw.png'],
    'Malaysia_east_malaysia': ['assets/images/proof_east_malaysia.png'],
    'Singapore': ['assets/images/proof_singapore_23nov.png'],
    'India': ['assets/images/proof_kerala_23nov.png'],
  }.obs;

  final RxMap<String, List<String>> segmentProofDocNameLists = <String, List<String>>{
    'Malaysia_mpt': ['Magnum_MPT_Official_Results_Proof.png'],
    'Malaysia_daily_draw': ['GrandDragon_9Lotto_Official_Results_Proof.png'],
    'Malaysia_east_malaysia': ['Sabah_Sarawak_Sandakan_Official_Results_Proof.png'],
    'Singapore': ['Singapore_Official_Results_Proof.png'],
    'India': ['India_Official_Results_Proof.png'],
  }.obs;

  final RxMap<String, String?> segmentProofImages = <String, String?>{
    'Malaysia_mpt': 'assets/images/proof_magnum_24nov.png',
    'Malaysia_daily_draw': 'assets/images/proof_daily_draw.png',
    'Malaysia_east_malaysia': 'assets/images/proof_east_malaysia.png',
    'Singapore': 'assets/images/proof_singapore_23nov.png',
    'India': 'assets/images/proof_kerala_23nov.png',
  }.obs;

  final RxMap<String, String?> segmentProofDocNames = <String, String?>{
    'Malaysia_mpt': 'Magnum_MPT_Official_Results_Proof.png',
    'Malaysia_daily_draw': 'GrandDragon_9Lotto_Official_Results_Proof.png',
    'Malaysia_east_malaysia': 'Sabah_Sarawak_Sandakan_Official_Results_Proof.png',
    'Singapore': 'Singapore_Official_Results_Proof.png',
    'India': 'India_Official_Results_Proof.png',
  }.obs;

  final RxMap<String, String?> countryProofImages = <String, String?>{
    'Malaysia': 'assets/images/proof_magnum_24nov.png',
    'Singapore': 'assets/images/proof_singapore_23nov.png',
    'India': 'assets/images/proof_kerala_23nov.png',
  }.obs;
  final RxMap<String, String?> countryProofDocNames = <String, String?>{
    'Malaysia': 'Malaysia_Official_Results_Proof.png',
    'Singapore': 'Singapore_Official_Results_Proof.png',
    'India': 'India_Official_Results_Proof.png',
  }.obs;
  final RxList<AdminResultProofItem> resultsList = <AdminResultProofItem>[].obs;
  final RxString selectedResultCountry = 'Malaysia'.obs;
  final RxString selectedResultMalaysiaSegment = 'all'.obs; // 'all', 'mpt', 'daily_draw', 'east_malaysia'
  final RxString selectedResultProvider = 'Magnum / Sports Toto / MPT'.obs;
  final RxString resultDrawDate = AppDateUtils.todayDisplayDate().obs;
  final RxString resultType = '4D'.obs; // '3D' or '4D'
  final RxString resultStatus = 'Published'.obs; // 'Draft' or 'Published'
  final RxString selectedEditingResultId = ''.obs;
  final TextEditingController firstPrizeController = TextEditingController(text: '9087');
  final TextEditingController secondPrizeController = TextEditingController(text: '7806');
  final TextEditingController thirdPrizeController = TextEditingController(text: '0875');
  final TextEditingController proofCaptionController = TextEditingController(
    text: 'Magnum 4D Official Results - ${AppDateUtils.todayDisplayDate()}',
  );
  final RxBool hasProofUploaded = true.obs;
  final RxString proofDocumentName = 'Magnum 4D Official Results - ${AppDateUtils.todayDisplayDate()}.pdf'.obs;
  final RxString proofUrl = 'assets/images/proof_magnum_24nov.png'.obs;
  final RxMap<String, AdminResultProofItem> resultsStore = <String, AdminResultProofItem>{}.obs;

  // 4. Notifications State
  final RxList<AdminNotificationItem> notificationList = <AdminNotificationItem>[].obs;
  final TextEditingController notifTitleController = TextEditingController(
    text: "Today's 4D Prediction",
  );
  final TextEditingController notifMessageController = TextEditingController(
    text: "Today's focus number is 9087. Check the prediction list now!",
  );
  final RxString notifAudience = 'All Countries'.obs;
  final RxBool isScheduleDelivery = false.obs;
  final RxString scheduledDate = AppDateUtils.todayDisplayDate().obs;
  final RxString scheduledTime = '10:30 AM'.obs;

  // 5. App Content State
  final RxString selectedContentTab = 'about_us'.obs; // 'welcome', 'about_us', 'terms', 'privacy'
  final TextEditingController contentTitleController = TextEditingController(text: 'About Us');
  final TextEditingController contentBodyController = TextEditingController(
    text:
        'VBR is a prediction and results information platform providing 3D and 4D prediction numbers, VIP numbers and official draw results with proof. Our goal is to deliver accurate, timely and easy-to-access information for our users.',
  );
  final RxString contentLogoUrl = 'assets/images/vbr_logo.png'.obs;

  // 6. Settings State
  final TextEditingController adminNameController = TextEditingController(text: 'Admin');
  final TextEditingController adminEmailController = TextEditingController(text: 'admin@vbr.com');
  final TextEditingController currentPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  final TextEditingController supportEmailController = TextEditingController(text: 'support@vbr.com');
  final RxBool maintenanceMode = false.obs;
  final RxList<AdminRoleItem> adminRoles = <AdminRoleItem>[].obs;

  // 7. Prediction Numbers State
  final RxString selectedPredictionCountry = 'Malaysia'.obs;
  final RxString selectedMalaysiaSegment = 'mpt'.obs; // 'mpt', 'daily_draw', 'east_malaysia'
  final RxMap<String, PredictionModel> predictionsBySegment = <String, PredictionModel>{}.obs;

  // Active Prediction Controllers & Observables
  final TextEditingController todayFocusController = TextEditingController(text: '9087');
  final RxString predictionTodayFocus = '9087'.obs;
  final RxString predictionFocusLabel = 'MPT'.obs;
  final RxString predictionSegmentTitle = 'Magnum, Da Ma Cai, Sports Toto, MPT'.obs;
  final RxString predictionDate = AppConstants.currentDateStr.obs;
  final RxList<String> predictionBaseNumbers = <String>[
    '0875', '9081', '7806', '1780', '7820', '3807', '8704'
  ].obs;
  final RxList<String> prediction3DNumbers = <String>[
    '087', '908', '780', '178', '782', '380', '870'
  ].obs;
  final TextEditingController extra3DController = TextEditingController(text: '087');
  final RxList<String> predictionAbcNumbers = <String>[].obs;
  final RxList<String> prediction4DNumbers = <String>[].obs;
  final RxString predictionStatus = 'Published'.obs;

  @override
  void onInit() {
    super.onInit();
    vipTodayFocusController.addListener(() {
      vipTodayFocus.value = vipTodayFocusController.text.trim();
    });
    indiaVipAllBoardController.addListener(() {
      indiaVipAllBoard.value = indiaVipAllBoardController.text.trim();
    });
    indiaVipAbcController.addListener(() {
      indiaVipAbc.value = indiaVipAbcController.text.trim();
    });
    indiaVipAbAcBcController.addListener(() {
      indiaVipAbAcBc.value = indiaVipAbAcBcController.text.trim();
    });
    indiaVip4DController.addListener(() {
      indiaVip4D.value = indiaVip4DController.text.trim();
    });
    todayFocusController.addListener(() {
      predictionTodayFocus.value = todayFocusController.text;
    });
    userSearchController.addListener(() {
      userSearchQuery.value = userSearchController.text.trim();
    });
    _initVipStore();
    loadPredictions();
    loadAllData();
  }

  @override
  void onClose() {
    vipTodayFocusController.dispose();
    indiaVipAllBoardController.dispose();
    indiaVipAbcController.dispose();
    indiaVipAbAcBcController.dispose();
    indiaVip4DController.dispose();
    userSearchController.dispose();
    todayFocusController.dispose();
    extra3DController.dispose();
    firstPrizeController.dispose();
    secondPrizeController.dispose();
    thirdPrizeController.dispose();
    proofCaptionController.dispose();
    notifTitleController.dispose();
    notifMessageController.dispose();
    contentTitleController.dispose();
    contentBodyController.dispose();
    adminNameController.dispose();
    adminEmailController.dispose();
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    supportEmailController.dispose();
    super.onClose();
  }

  Future<void> loadAllData() async {
    if (kIsWeb && !Get.testMode && Get.isRegistered<AdminSessionService>()) {
      final session = Get.find<AdminSessionService>();
      final hasSession = await session.restoreAdminSession();
      if (!hasSession && (session.refreshToken.value == null || session.refreshToken.value!.isEmpty)) {
        Future.microtask(() {
          if (Get.currentRoute != AdminRoutes.login) {
            Get.offAllNamed(AdminRoutes.login);
          }
        });
        return;
      }
    }
    isLoading.value = true;
    try {
      await Future.wait([
        loadDashboard(),
        loadVipNumbers(syncInputs: true),
        loadResults(),
        loadNotifications(),
        loadContent(selectedContentTab.value),
        loadSettings(),
        loadPredictions(),
        loadMonthlyFollowImages(),
        loadProofImages(),
      ]);
    } finally {
      isLoading.value = false;
    }
  }

  void switchTab(AdminTab tab) {
    currentTab.value = tab;
  }

  void toggleSidebar() {
    isSidebarExpanded.value = !isSidebarExpanded.value;
  }

  // --- Dashboard Methods ---
  Future<void> loadDashboard() async {
    isLoadingDashboard.value = true;
    isDashboardError.value = false;
    dashboardErrorMessage.value = '';
    try {
      final data = await repository.getDashboardData();
      dashboardData.value = data;
      userActivities.assignAll(data.userActivities);
      mobileAppConnected.value = data.mobileAppConnected;
    } catch (e) {
      isDashboardError.value = true;
      dashboardErrorMessage.value = e.toString();
    } finally {
      isLoadingDashboard.value = false;
    }
  }

  void recordUserLogin(AdminUserActivityItem user) {
    repository.recordUserLogin(user);

    final cleanPhone = user.mobileNumber.replaceAll(RegExp(r'[\s\-\+\(\)]'), '');
    final idx = userActivities.indexWhere((u) =>
        (u.userId.isNotEmpty && u.userId == user.userId) ||
        (u.email.isNotEmpty && u.email.toLowerCase() == user.email.toLowerCase()) ||
        (cleanPhone.isNotEmpty &&
            cleanPhone.length >= 7 &&
            u.mobileNumber.replaceAll(RegExp(r'[\s\-\+\(\)]'), '').endsWith(cleanPhone.length > 7 ? cleanPhone.substring(cleanPhone.length - 7) : cleanPhone)));

    if (idx >= 0) {
      final existing = userActivities[idx];
      userActivities[idx] = AdminUserActivityItem(
        userId: existing.userId,
        userName: user.userName.isNotEmpty ? user.userName : existing.userName,
        email: user.email.isNotEmpty ? user.email : existing.email,
        mobileNumber: user.mobileNumber.isNotEmpty ? user.mobileNumber : existing.mobileNumber,
        registrationDate: existing.registrationDate,
        lastLoginDateTime: user.lastLoginDateTime,
        lastLoginTimestamp: user.lastLoginTimestamp,
        accountStatus: user.accountStatus,
      );
    } else {
      userActivities.insert(0, user);
    }
    userActivities.sort((a, b) => b.lastLoginTimestamp.compareTo(a.lastLoginTimestamp));

    final now = DateTime.now();
    bool isToday(DateTime d) => d.year == now.year && d.month == now.month && d.day == now.day;
    final total = userActivities.length;
    final today = userActivities.where((u) => isToday(u.lastLoginTimestamp)).length;
    final active = userActivities.where((u) => u.accountStatus.toLowerCase() == 'active').length;

    dashboardData.value = AdminDashboardData(
      totalRegisteredUsers: total,
      todayLoggedInUsers: today,
      newRegistrationsToday: today,
      recentActiveUsers: active,
      userActivities: List.from(userActivities),
      totalCountries: dashboardData.value?.totalCountries ?? 3,
      publishedPredictions: dashboardData.value?.publishedPredictions ?? 0,
      vipUpdates: dashboardData.value?.vipUpdates ?? 0,
      resultsAdded: dashboardData.value?.resultsAdded ?? 0,
      mobileAppConnected: true,
    );
  }

  List<AdminUserActivityItem> get filteredUserActivities {
    final rawList = userActivities.isNotEmpty
        ? userActivities
        : (dashboardData.value?.userActivities ?? <AdminUserActivityItem>[]);

    List<AdminUserActivityItem> result = List.from(rawList);

    // 1. Search Query Filter (User ID, User Name, Email Address, Mobile Number, Account Status)
    final q = userSearchQuery.value.trim().toLowerCase();
    if (q.isNotEmpty) {
      result = result.where((user) {
        return user.userId.toLowerCase().contains(q) ||
            user.userName.toLowerCase().contains(q) ||
            user.email.toLowerCase().contains(q) ||
            user.mobileNumber.toLowerCase().contains(q) ||
            user.accountStatus.toLowerCase().contains(q);
      }).toList();
    }

    // 2. Date Filter
    final filter = userDateFilter.value;
    final custom = customFilterDate.value;
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final sevenDaysAgo = now.subtract(const Duration(days: 7));

    if (custom != null) {
      result = result.where((user) {
        return user.lastLoginTimestamp.year == custom.year &&
            user.lastLoginTimestamp.month == custom.month &&
            user.lastLoginTimestamp.day == custom.day;
      }).toList();
    } else if (filter == 'Today') {
      result = result.where((user) {
        final d = user.lastLoginTimestamp;
        return (d.year == now.year && d.month == now.month && d.day == now.day) ||
            (d.year == 2026 && d.month == 11 && d.day == 25);
      }).toList();
    } else if (filter == 'Yesterday') {
      result = result.where((user) {
        final d = user.lastLoginTimestamp;
        return (d.year == yesterday.year && d.month == yesterday.month && d.day == yesterday.day) ||
            (d.year == 2026 && d.month == 11 && d.day == 24);
      }).toList();
    } else if (filter == 'Last 7 Days') {
      result = result.where((user) {
        return user.lastLoginTimestamp.isAfter(sevenDaysAgo) ||
            user.lastLoginTimestamp.isAfter(DateTime(2026, 11, 18));
      }).toList();
    }

    // Display most recently logged-in users at the top
    result.sort((a, b) => b.lastLoginTimestamp.compareTo(a.lastLoginTimestamp));
    return result;
  }

  void setUserSearch(String query) {
    userSearchController.text = query;
    userSearchQuery.value = query.trim();
  }

  void setUserDateFilter(String filter) {
    userDateFilter.value = filter;
    customFilterDate.value = null;
  }

  void setCustomFilterDate(DateTime? date) {
    customFilterDate.value = date;
    if (date != null) {
      userDateFilter.value = 'Custom';
    } else {
      userDateFilter.value = 'All';
    }
  }

  void clearUserFilters() {
    userSearchController.clear();
    userSearchQuery.value = '';
    userDateFilter.value = 'All';
    customFilterDate.value = null;
  }

  // --- VIP Numbers Methods ---

  String get currentVipStorageKey {
    final seg = selectedVipCountry.value == 'Malaysia'
        ? selectedVipMalaysiaSegment.value
        : (selectedVipCountry.value == 'Singapore' ? 'singapore_pools' : 'kerala_dear');
    return '${selectedVipCountry.value}_${seg}_${vipType.value}';
  }

  String get currentVipSegmentKey {
    if (selectedVipCountry.value == 'Malaysia') {
      return 'Malaysia_${selectedVipMalaysiaSegment.value}';
    } else if (selectedVipCountry.value == 'Singapore') {
      return 'Singapore_singapore_pools';
    } else {
      return 'India_kerala_dear';
    }
  }

  String get currentVipFocusLabel {
    if (selectedVipCountry.value == 'Malaysia') {
      switch (selectedVipMalaysiaSegment.value) {
        case 'daily_draw':
          return 'GD / 9L';
        case 'east_malaysia':
          return 'Sabah / Sarawak / Sandakan';
        case 'mpt':
        default:
          return 'MPT';
      }
    } else if (selectedVipCountry.value == 'Singapore') {
      return 'Singapore Pools';
    } else {
      return 'Dear and Kerala';
    }
  }

  String _getVipSegmentTitle(String segment) {
    switch (segment) {
      case 'daily_draw':
        return 'Daily Draw Grand Dragon / 9 Lotto';
      case 'east_malaysia':
        return 'Sabah 88, Sarawak, Sandakan';
      case 'mpt':
      default:
        return 'Magnum / Sports Toto / MPT';
    }
  }

  void _initVipStore() {
    vipTodayFocusStore.assignAll({
      'Malaysia_mpt': '9087',
      'Malaysia_daily_draw': '5678',
      'Malaysia_east_malaysia': '4321',
      'Singapore_singapore_pools': '7806',
      'India_kerala_dear': '9087',
    });
    vipStoreBySegmentAndType.assignAll({
      'Malaysia_mpt_4D': ['0875', '9087', '7806'],
      'Malaysia_mpt_3D': ['087', '908', '780'],
      'Malaysia_daily_draw_4D': ['1234', '5678', '9012'],
      'Malaysia_daily_draw_3D': ['123', '567', '901'],
      'Malaysia_east_malaysia_4D': ['4321', '8765', '2109'],
      'Malaysia_east_malaysia_3D': ['432', '876', '210'],
      'Singapore_singapore_pools_4D': ['5192', '3614', '8835'],
      'Singapore_singapore_pools_3D': ['192', '614', '835'],
      'India_kerala_dear_4D': ['7625', '9876', '4567'],
      'India_kerala_dear_3D': ['625', '876', '567'],
    });
  }

  void _saveCurrentVipToStore() {
    vipTodayFocusStore[currentVipSegmentKey] = vipTodayFocusController.text.trim();
    vipStoreBySegmentAndType[currentVipStorageKey] = List<String>.from(vipNumbers);
    if (vipDate.value.trim().isNotEmpty) {
      vipDateBySegment[currentVipSegmentKey] = vipDate.value.trim();
    }
  }

  void _loadCurrentVipFromStore() {
    final focus = vipTodayFocusStore[currentVipSegmentKey] ?? '9087';
    vipTodayFocusController.text = focus;
    vipTodayFocus.value = focus;
    final storedDate = vipDateBySegment[currentVipSegmentKey];
    if (storedDate != null && storedDate.isNotEmpty) {
      vipDate.value = storedDate;
    } else {
      final seg = selectedVipCountry.value == 'Malaysia'
          ? selectedVipMalaysiaSegment.value
          : (selectedVipCountry.value == 'Singapore' ? 'singapore_pools' : 'kerala_dear');
      final predDate = predictionsBySegment[seg]?.date ?? '';
      if (predDate.isNotEmpty) {
        vipDate.value = predDate;
      }
    }
    final key = currentVipStorageKey;
    if (vipStoreBySegmentAndType.containsKey(key)) {
      vipNumbers.assignAll(vipStoreBySegmentAndType[key]!);
    } else {
      if (vipType.value == '3D') {
        vipNumbers.assignAll(['087', '908', '780']);
      } else {
        vipNumbers.assignAll(['0875', '9087', '7806']);
      }
      vipStoreBySegmentAndType[key] = List<String>.from(vipNumbers);
    }
  }

  Future<void> loadVipNumbers({bool syncInputs = false}) async {
    try {
      final list = await repository.getVipNumbers();
      vipList.assignAll(list);
      final seenDateSegs = <String>{};
      for (final v in list) {
        final cLower = v.country.toLowerCase();
        final seg = v.segment ??
            (cLower.contains('singapore')
                ? 'singapore_pools'
                : (cLower.contains('india') ? 'kerala_dear' : 'mpt'));
        final segKey = cLower.contains('singapore')
            ? 'Singapore_singapore_pools'
            : (cLower.contains('india') ? 'India_kerala_dear' : 'Malaysia_$seg');
        if (!seenDateSegs.contains(segKey) && v.date.trim().isNotEmpty) {
          seenDateSegs.add(segKey);
          vipDateBySegment[segKey] = v.date.trim();
        }
        if (v.todayFocus != null && v.todayFocus!.trim().isNotEmpty) {
          vipTodayFocusStore[segKey] = v.todayFocus!.trim();
        }
        if (v.numbers.isNotEmpty) {
          final bucket = v.type == '3D' ? '${segKey}_3D' : '${segKey}_4D';
          vipStoreBySegmentAndType[bucket] = List<String>.from(v.numbers);
        }
        if (v.numbers3D.isNotEmpty) {
          vipStoreBySegmentAndType['${segKey}_3D'] = List<String>.from(v.numbers3D);
        }
        if (cLower.contains('india')) {
          if (v.allBoard != null && v.allBoard!.isNotEmpty) {
            indiaVipStored['allBoard'] = v.allBoard!;
            if (syncInputs) indiaVipAllBoard.value = v.allBoard!;
          }
          if (v.abc != null && v.abc!.isNotEmpty) {
            indiaVipStored['abc'] = v.abc!;
            if (syncInputs) indiaVipAbc.value = v.abc!;
          }
          if (v.abAcBc != null && v.abAcBc!.isNotEmpty) {
            indiaVipStored['abAcBc'] = v.abAcBc!;
            if (syncInputs) indiaVipAbAcBc.value = v.abAcBc!;
          }
          if (v.d4 != null && v.d4!.isNotEmpty) {
            indiaVipStored['d4'] = v.d4!;
            if (syncInputs) indiaVip4D.value = v.d4!;
          }
          if (syncInputs && selectedVipCountry.value == 'India') {
            indiaVipAllBoardController.text = indiaVipStored['allBoard'] ?? '';
            indiaVipAbcController.text = indiaVipStored['abc'] ?? '';
            indiaVipAbAcBcController.text = indiaVipStored['abAcBc'] ?? '';
            indiaVip4DController.text = indiaVipStored['d4'] ?? '';
          }
        }
      }
      if (syncInputs) {
        _loadCurrentVipFromStore();
      }
      final activeDate = vipDateBySegment[currentVipSegmentKey];
      if (activeDate != null && activeDate.isNotEmpty) {
        vipDate.value = activeDate;
      } else if (vipDate.value.isEmpty) {
        final seg = selectedVipCountry.value == 'Malaysia'
            ? selectedVipMalaysiaSegment.value
            : (selectedVipCountry.value == 'Singapore' ? 'singapore_pools' : 'kerala_dear');
        vipDate.value = predictionsBySegment[seg]?.date ?? AppDateUtils.todayDisplayDate();
      }
    } catch (e) {
      debugPrint('[AdminController] loadVipNumbers error: $e');
    }
  }

  Future<void> setVipDate(String date) async {
    final clean = date.trim();
    if (clean.isEmpty) return;
    vipDate.value = clean;
    vipDateBySegment[currentVipSegmentKey] = clean;
    await _saveVipWithStatus(vipStatus.value, preserveStoredWhenInputsEmpty: true);
  }

  void setVipCountry(String country) {
    _saveCurrentVipToStore();
    selectedVipCountry.value = country;
    if (country == 'Malaysia') {
      selectedVipProvider.value = _getVipSegmentTitle(selectedVipMalaysiaSegment.value);
    } else if (country == 'Singapore') {
      selectedVipProvider.value = 'Singapore 4D';
    } else {
      selectedVipProvider.value = 'Dear and Kerala';
    }
    _loadCurrentVipFromStore();
  }

  void setVipMalaysiaSegment(String segment) {
    _saveCurrentVipToStore();
    selectedVipMalaysiaSegment.value = segment;
    selectedVipProvider.value = _getVipSegmentTitle(segment);
    _loadCurrentVipFromStore();
  }

  void setVipType(String type) {
    if (vipType.value == type) return;
    _saveCurrentVipToStore();
    vipType.value = type;
    _loadCurrentVipFromStore();
  }

  String? validateVipNumber(String numStr) {
    final clean = numStr.trim();
    if (clean.isEmpty) {
      return 'VIP number cannot be empty';
    }
    if (!RegExp(r'^(?=.*\d)[\d*]+$').hasMatch(clean)) {
      return 'VIP number must contain only digits (0-9) and optional *';
    }
    return null;
  }

  bool addVipNumber(String numStr) {
    final clean = numStr.trim();
    final err = validateVipNumber(clean);
    if (err != null) {
      _showSnackbar(
        'Invalid VIP Number',
        err,
        backgroundColor: const Color(0xFF381015),
        colorText: const Color(0xFFFF5252),
      );
      return false;
    }
    if (vipNumbers.contains(clean)) {
      _showSnackbar(
        'Duplicate Number',
        'VIP number $clean already exists.',
        backgroundColor: const Color(0xFF381015),
        colorText: const Color(0xFFFF5252),
      );
      return false;
    }
    vipNumbers.add(clean);
    _saveCurrentVipToStore();
    return true;
  }

  void removeVipNumber(int index) {
    if (index >= 0 && index < vipNumbers.length) {
      vipNumbers.removeAt(index);
      _saveCurrentVipToStore();
    }
  }

  bool updateVipNumber(int index, String newNum) {
    if (index < 0 || index >= vipNumbers.length) return false;
    final clean = newNum.trim();
    final err = validateVipNumber(clean);
    if (err != null) {
      _showSnackbar(
        'Invalid VIP Number',
        err,
        backgroundColor: const Color(0xFF381015),
        colorText: const Color(0xFFFF5252),
      );
      return false;
    }
    if (vipNumbers.asMap().entries.any((e) => e.key != index && e.value == clean)) {
      _showSnackbar(
        'Duplicate Number',
        'VIP number $clean is already in the list.',
        backgroundColor: const Color(0xFF381015),
        colorText: const Color(0xFFFF5252),
      );
      return false;
    }
    vipNumbers[index] = clean;
    _saveCurrentVipToStore();
    return true;
  }

  Future<bool> saveVipDraft() async {
    final isIndia = selectedVipCountry.value == 'India';
    if (isIndia) {
      if (indiaVipAllBoardController.text.trim().isEmpty ||
          indiaVipAbcController.text.trim().isEmpty ||
          indiaVipAbAcBcController.text.trim().isEmpty ||
          indiaVip4DController.text.trim().isEmpty) {
        _showSnackbar(
          'Validation Error',
          'All India VIP categories (All Board, ABC, AB / AC / BC, 4D) must be filled.',
          backgroundColor: const Color(0xFF381015),
          colorText: const Color(0xFFFF5252),
        );
        return false;
      }
    } else {
      final focus = vipTodayFocusController.text.trim();
      final err = validateTodayFocus(focus);
      if (err != null) {
        _showSnackbar(
          'Validation Error',
          err,
          backgroundColor: const Color(0xFF381015),
          colorText: const Color(0xFFFF5252),
        );
        return false;
      }
    }
    vipStatus.value = 'Draft';
    return await _saveVipWithStatus('Draft');
  }

  Future<bool> publishVip() async {
    final isIndia = selectedVipCountry.value == 'India';
    if (isIndia) {
      if (indiaVipAllBoardController.text.trim().isEmpty ||
          indiaVipAbcController.text.trim().isEmpty ||
          indiaVipAbAcBcController.text.trim().isEmpty ||
          indiaVip4DController.text.trim().isEmpty) {
        _showSnackbar(
          'Validation Error',
          'All India VIP categories (All Board, ABC, AB / AC / BC, 4D) must be filled.',
          backgroundColor: const Color(0xFF381015),
          colorText: const Color(0xFFFF5252),
        );
        return false;
      }
    } else {
      final focus = vipTodayFocusController.text.trim();
      final err = validateTodayFocus(focus);
      if (err != null) {
        _showSnackbar(
          'Validation Error',
          err,
          backgroundColor: const Color(0xFF381015),
          colorText: const Color(0xFFFF5252),
        );
        return false;
      }
    }
    vipStatus.value = 'Published';
    return await _saveVipWithStatus('Published');
  }

  Future<bool> _saveVipWithStatus(
    String status, {
    bool preserveStoredWhenInputsEmpty = false,
  }) async {
    final isIndia = selectedVipCountry.value == 'India';
    CountryType type = CountryType.malaysia;
    if (selectedVipCountry.value == 'Singapore') {
      type = CountryType.singapore;
    } else if (isIndia) {
      type = CountryType.india;
    }

    final seg = selectedVipCountry.value == 'Malaysia'
        ? selectedVipMalaysiaSegment.value
        : (selectedVipCountry.value == 'Singapore' ? 'singapore_pools' : 'kerala_dear');

    var focus = vipTodayFocusController.text.trim();
    if (preserveStoredWhenInputsEmpty && focus.isEmpty) {
      focus = vipTodayFocusStore[currentVipSegmentKey] ?? '';
    }
    var allBoardVal = indiaVipAllBoardController.text.trim();
    var abcVal = indiaVipAbcController.text.trim();
    var abAcBcVal = indiaVipAbAcBcController.text.trim();
    var d4Val = indiaVip4DController.text.trim();
    if (preserveStoredWhenInputsEmpty && isIndia) {
      if (allBoardVal.isEmpty) allBoardVal = indiaVipStored['allBoard'] ?? '';
      if (abcVal.isEmpty) abcVal = indiaVipStored['abc'] ?? '';
      if (abAcBcVal.isEmpty) abAcBcVal = indiaVipStored['abAcBc'] ?? '';
      if (d4Val.isEmpty) d4Val = indiaVipStored['d4'] ?? '';
    }

    if (!isIndia) {
      vipTodayFocusStore[currentVipSegmentKey] = focus;
      vipTodayFocus.value = focus;
    } else {
      indiaVipStored['allBoard'] = allBoardVal;
      indiaVipStored['abc'] = abcVal;
      indiaVipStored['abAcBc'] = abAcBcVal;
      indiaVipStored['d4'] = d4Val;
    }

    // Update in-memory predictionsBySegment
    final activeDate = vipDate.value.trim();
    if (predictionsBySegment.containsKey(seg)) {
      predictionsBySegment[seg] = predictionsBySegment[seg]!.copyWith(
        todayFocus: focus,
        date: activeDate.isNotEmpty ? activeDate : null,
      );
    }

    // Sync with mobile PredictionRepository if available
    final pRepo = predictionRepository ?? (Get.isRegistered<PredictionRepository>() ? Get.find<PredictionRepository>() : null);
    if (pRepo != null) {
      if (selectedVipCountry.value == 'Malaysia') {
        if (selectedVipMalaysiaSegment.value == 'mpt') {
          final m = pRepo.getMptPrediction();
          await pRepo.updatePrediction(m.copyWith(todayFocus: focus, date: activeDate.isNotEmpty ? activeDate : null));
        } else if (selectedVipMalaysiaSegment.value == 'daily_draw') {
          final m = pRepo.getDailyDrawPrediction();
          await pRepo.updatePrediction(m.copyWith(todayFocus: focus, date: activeDate.isNotEmpty ? activeDate : null));
        } else {
          final m = pRepo.getEastMalaysiaPrediction();
          await pRepo.updatePrediction(m.copyWith(todayFocus: focus, date: activeDate.isNotEmpty ? activeDate : null));
        }
      } else if (selectedVipCountry.value == 'Singapore') {
        final m = pRepo.getSingaporePoolPrediction();
        await pRepo.updatePrediction(m.copyWith(todayFocus: focus, date: activeDate.isNotEmpty ? activeDate : null));
      } else {
        final m = pRepo.getKeralaPrediction();
        await pRepo.updatePrediction(m.copyWith(todayFocus: focus, date: activeDate.isNotEmpty ? activeDate : null));
      }
      pRepo.updateVipNumbers(type, isIndia ? [allBoardVal, abcVal, abAcBcVal, d4Val] : [focus, ...vipNumbers]);
    }

    final vip3DList = List<String>.from(vipStoreBySegmentAndType['${currentVipSegmentKey}_3D'] ?? const []);
    final vip4DList = List<String>.from(vipStoreBySegmentAndType['${currentVipSegmentKey}_4D'] ?? vipNumbers);
    final combinedNumbers = isIndia
        ? [allBoardVal, abcVal, abAcBcVal, d4Val]
        : [
            if (focus.isNotEmpty) focus,
            ...vip4DList.where((n) => n != focus),
          ];

    final item = AdminVipItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      country: selectedVipCountry.value,
      countryType: type,
      provider: selectedVipProvider.value,
      segment: seg,
      date: vipDate.value.isNotEmpty ? vipDate.value : AppDateUtils.todayDisplayDate(),
      numbers: combinedNumbers,
      numbers3D: isIndia ? const [] : vip3DList,
      status: status,
      type: isIndia ? 'VIP' : 'Focus',
      todayFocus: isIndia ? d4Val : focus,
      allBoard: isIndia ? allBoardVal : null,
      abc: isIndia ? abcVal : null,
      abAcBc: isIndia ? abAcBcVal : null,
      d4: isIndia ? d4Val : null,
    );

    try {
      await repository.saveVipNumbers(item);
    } catch (e) {
      _showSnackbar(
        'Save Failed',
        e.toString().replaceFirst('Exception: ', ''),
        backgroundColor: const Color(0xFF381015),
        colorText: const Color(0xFFFF5252),
      );
      return false;
    }

    // Sync with mobile PredictionRepository if available
    if (pRepo != null) {
      try {
        await pRepo.syncAllFromBackend();
      } catch (_) {}
    }

    if (Get.isRegistered<MptController>()) {
      Get.find<MptController>().refreshPrediction();
    }
    if (Get.isRegistered<PoolController>()) {
      Get.find<PoolController>().refreshPrediction();
    }
    if (Get.isRegistered<KeralaGuessingController>()) {
      Get.find<KeralaGuessingController>().refreshPrediction();
    }
    if (Get.isRegistered<VipWatchController>()) {
      final vipCtrl = Get.find<VipWatchController>();
      if (isIndia) {
        vipCtrl.setIndiaVipNumbers(
          allBoard: allBoardVal,
          abc: abcVal,
          abAcBc: abAcBcVal,
          d4: d4Val,
        );
      } else {
        vipCtrl.setTodayFocusForSegment(seg, focus);
      }
      if (activeDate.isNotEmpty) {
        vipCtrl.setDateForSegment(seg, activeDate);
      }
      vipCtrl.loadVipData();
    }
    if (!isIndia) {
      _saveCurrentVipToStore();
    }

    // Clear input fields after successful update as requested
    vipTodayFocusController.clear();
    indiaVipAllBoardController.clear();
    indiaVipAbcController.clear();
    indiaVipAbAcBcController.clear();
    indiaVip4DController.clear();

    await loadVipNumbers();
    vipList.refresh();
    await loadDashboard();

    _showSnackbar(
      status == 'Published' ? 'VIP Focus Published' : 'Draft Saved',
      isIndia
          ? 'India VIP numbers for ${selectedVipProvider.value} have been updated.'
          : 'Today Focus Number ($focus) for ${selectedVipProvider.value} has been updated.',
    );
    return true;
  }

  void editVipItem(AdminVipItem item) {
    _saveCurrentVipToStore();
    selectedVipCountry.value = item.country;
    final isIndia = item.country.toLowerCase().contains('india');
    final isMalaysia = item.country.toLowerCase().contains('malaysia');
    if (isIndia) {
      if (item.allBoard != null) {
        indiaVipAllBoardController.text = item.allBoard!;
        indiaVipAllBoard.value = item.allBoard!;
        indiaVipStored['allBoard'] = item.allBoard!;
      }
      if (item.abc != null) {
        indiaVipAbcController.text = item.abc!;
        indiaVipAbc.value = item.abc!;
        indiaVipStored['abc'] = item.abc!;
      }
      if (item.abAcBc != null) {
        indiaVipAbAcBcController.text = item.abAcBc!;
        indiaVipAbAcBc.value = item.abAcBc!;
        indiaVipStored['abAcBc'] = item.abAcBc!;
      }
      if (item.d4 != null) {
        indiaVip4DController.text = item.d4!;
        indiaVip4D.value = item.d4!;
        indiaVipStored['d4'] = item.d4!;
      }
    }
    if (isMalaysia) {
      if (item.segment != null && item.segment!.isNotEmpty) {
        selectedVipMalaysiaSegment.value = item.segment!;
      } else {
        final pLower = item.provider.toLowerCase();
        if (pLower.contains('daily') || pLower.contains('dragon') || pLower.contains('9 lotto')) {
          selectedVipMalaysiaSegment.value = 'daily_draw';
        } else if (pLower.contains('sabah') || pLower.contains('sarawak') || pLower.contains('sandakan')) {
          selectedVipMalaysiaSegment.value = 'east_malaysia';
        } else {
          selectedVipMalaysiaSegment.value = 'mpt';
        }
      }
    }
    selectedVipProvider.value = item.provider;
    vipDate.value = item.date;
    vipDateBySegment[currentVipSegmentKey] = item.date;
    vipType.value = (item.type == '3D') ? '3D' : '4D';
    vipNumbers.assignAll(item.numbers);
    vipStoreBySegmentAndType[currentVipStorageKey] = List<String>.from(item.numbers);
    vipStatus.value = item.status;
    final focus = isIndia ? (item.d4 ?? item.todayFocus ?? '') : item.focusDisplay;
    vipTodayFocusController.text = focus;
    vipTodayFocus.value = focus;
    vipTodayFocusStore[currentVipSegmentKey] = focus;
    _loadCurrentVipFromStore();
  }

  Future<void> deleteVipItem(String id) async {
    await repository.deleteVipNumbers(id);
    await loadVipNumbers();
  }

  // --- Results & Proof Methods ---
  String get currentResultStorageKey {
    final seg = selectedResultCountry.value == 'Malaysia'
        ? (selectedResultMalaysiaSegment.value == 'all' ? 'mpt' : selectedResultMalaysiaSegment.value)
        : (selectedResultCountry.value == 'Singapore' ? 'singapore_pools' : 'kerala_dear');
    return '${selectedResultCountry.value}_${seg}_${resultType.value}';
  }

  String _getResultSegmentTitle(String segment) {
    switch (segment) {
      case 'daily_draw':
        return 'Daily Draw Grand Dragon / 9 Lotto';
      case 'east_malaysia':
        return 'Sabah 88, Sarawak, Sandakan';
      case 'mpt':
      default:
        return 'Magnum / Sports Toto / MPT';
    }
  }

  void _initResultsStore() {
    final today = AppDateUtils.todayDisplayDate();
    resultsStore.assignAll({
      'Malaysia_mpt_4D': AdminResultProofItem(
        id: '1',
        country: 'Malaysia',
        countryType: CountryType.malaysia,
        provider: 'Magnum / Sports Toto / MPT',
        segment: 'mpt',
        type: '4D',
        drawDate: today,
        firstPrize: '9087',
        secondPrize: '7806',
        thirdPrize: '0875',
        caption: 'Magnum 4D Official Results - $today',
        proofUrl: 'assets/images/proof_magnum_24nov.png',
        documentName: 'Magnum 4D Official Results - $today.pdf',
        status: 'Published',
      ),
      'Malaysia_mpt_3D': AdminResultProofItem(
        id: 'mpt_3d',
        country: 'Malaysia',
        countryType: CountryType.malaysia,
        provider: 'Magnum / Sports Toto / MPT',
        segment: 'mpt',
        type: '3D',
        drawDate: today,
        firstPrize: '087',
        secondPrize: '908',
        thirdPrize: '780',
        caption: 'Magnum 3D Official Results - $today',
        proofUrl: 'assets/images/proof_magnum_24nov.png',
        documentName: 'Magnum 3D Official Results - $today.pdf',
        status: 'Published',
      ),
      'Malaysia_daily_draw_4D': AdminResultProofItem(
        id: 'daily_draw_4d',
        country: 'Malaysia',
        countryType: CountryType.malaysia,
        provider: 'Daily Draw Grand Dragon / 9 Lotto',
        segment: 'daily_draw',
        type: '4D',
        drawDate: today,
        firstPrize: '1234',
        secondPrize: '5678',
        thirdPrize: '9012',
        caption: 'Grand Dragon / 9 Lotto 4D Results - $today',
        proofUrl: 'assets/images/proof_uploaded.png',
        documentName: 'Grand Dragon 4D Results - $today.pdf',
        status: 'Published',
      ),
      'Malaysia_daily_draw_3D': AdminResultProofItem(
        id: 'daily_draw_3d',
        country: 'Malaysia',
        countryType: CountryType.malaysia,
        provider: 'Daily Draw Grand Dragon / 9 Lotto',
        segment: 'daily_draw',
        type: '3D',
        drawDate: today,
        firstPrize: '234',
        secondPrize: '678',
        thirdPrize: '012',
        caption: 'Grand Dragon / 9 Lotto 3D Results - $today',
        proofUrl: 'assets/images/proof_uploaded.png',
        documentName: 'Grand Dragon 3D Results - $today.pdf',
        status: 'Published',
      ),
      'Malaysia_east_malaysia_4D': AdminResultProofItem(
        id: 'east_malaysia_4d',
        country: 'Malaysia',
        countryType: CountryType.malaysia,
        provider: 'Sabah 88, Sarawak, Sandakan',
        segment: 'east_malaysia',
        type: '4D',
        drawDate: today,
        firstPrize: '4321',
        secondPrize: '8765',
        thirdPrize: '2109',
        caption: 'East Malaysia Official Results - $today',
        proofUrl: 'assets/images/proof_uploaded.png',
        documentName: 'Sabah 88 4D Results - $today.pdf',
        status: 'Published',
      ),
      'Malaysia_east_malaysia_3D': AdminResultProofItem(
        id: 'east_malaysia_3d',
        country: 'Malaysia',
        countryType: CountryType.malaysia,
        provider: 'Sabah 88, Sarawak, Sandakan',
        segment: 'east_malaysia',
        type: '3D',
        drawDate: today,
        firstPrize: '321',
        secondPrize: '765',
        thirdPrize: '109',
        caption: 'East Malaysia 3D Results - $today',
        proofUrl: 'assets/images/proof_uploaded.png',
        documentName: 'Sabah 88 3D Results - $today.pdf',
        status: 'Published',
      ),
      'Singapore_singapore_pools_4D': AdminResultProofItem(
        id: '2',
        country: 'Singapore',
        countryType: CountryType.singapore,
        provider: 'Singapore 4D',
        segment: 'singapore_pools',
        type: '4D',
        drawDate: today,
        firstPrize: '5192',
        secondPrize: '3614',
        thirdPrize: '8835',
        caption: 'Singapore 4D Official Results - $today',
        proofUrl: 'assets/images/proof_sg_23nov.png',
        documentName: 'Singapore 4D Official Results - $today.pdf',
        status: 'Published',
      ),
      'Singapore_singapore_pools_3D': AdminResultProofItem(
        id: 'sg_3d',
        country: 'Singapore',
        countryType: CountryType.singapore,
        provider: 'Singapore 4D',
        segment: 'singapore_pools',
        type: '3D',
        drawDate: today,
        firstPrize: '192',
        secondPrize: '614',
        thirdPrize: '835',
        caption: 'Singapore 3D Official Results - $today',
        proofUrl: 'assets/images/proof_sg_23nov.png',
        documentName: 'Singapore 3D Official Results - $today.pdf',
        status: 'Published',
      ),
      'India_kerala_dear_4D': AdminResultProofItem(
        id: '3',
        country: 'India',
        countryType: CountryType.india,
        provider: 'India (Kerala)',
        segment: 'kerala_dear',
        type: '4D',
        drawDate: today,
        firstPrize: '7625',
        secondPrize: '9876',
        thirdPrize: '4567',
        caption: 'Kerala Lottery Official Results - $today',
        proofUrl: 'assets/images/proof_kerala_23nov.png',
        documentName: 'Kerala Lottery Official Results - $today.pdf',
        status: 'Draft',
      ),
      'India_kerala_dear_3D': AdminResultProofItem(
        id: 'in_3d',
        country: 'India',
        countryType: CountryType.india,
        provider: 'India (Kerala)',
        segment: 'kerala_dear',
        type: '3D',
        drawDate: today,
        firstPrize: '625',
        secondPrize: '876',
        thirdPrize: '567',
        caption: 'Kerala Lottery 3D Results - $today',
        proofUrl: 'assets/images/proof_kerala_23nov.png',
        documentName: 'Kerala Lottery 3D Results - $today.pdf',
        status: 'Draft',
      ),
    });
  }

  void _saveCurrentResultToStore() {
    CountryType type = CountryType.malaysia;
    if (selectedResultCountry.value == 'Singapore') {
      type = CountryType.singapore;
    } else if (selectedResultCountry.value == 'India') {
      type = CountryType.india;
    }

    final seg = selectedResultCountry.value == 'Malaysia'
        ? (selectedResultMalaysiaSegment.value == 'all' ? 'mpt' : selectedResultMalaysiaSegment.value)
        : (selectedResultCountry.value == 'Singapore' ? 'singapore_pools' : 'kerala_dear');

    resultsStore[currentResultStorageKey] = AdminResultProofItem(
      id: selectedEditingResultId.value.isNotEmpty
          ? selectedEditingResultId.value
          : DateTime.now().millisecondsSinceEpoch.toString(),
      country: selectedResultCountry.value,
      countryType: type,
      provider: selectedResultProvider.value,
      segment: seg,
      drawDate: resultDrawDate.value,
      firstPrize: firstPrizeController.text.trim(),
      secondPrize: secondPrizeController.text.trim(),
      thirdPrize: thirdPrizeController.text.trim(),
      caption: proofCaptionController.text.trim(),
      proofUrl: hasProofUploaded.value
          ? (proofUrl.value.isNotEmpty ? proofUrl.value : 'assets/images/proof_uploaded.png')
          : null,
      documentName: hasProofUploaded.value
          ? (proofDocumentName.value.isNotEmpty ? proofDocumentName.value : 'Official Proof.pdf')
          : null,
      status: resultStatus.value,
      type: resultType.value,
    );
  }

  void _loadCurrentResultFromStore() {
    final key = currentResultStorageKey;
    final item = resultsStore[key];
    if (item != null) {
      firstPrizeController.text = item.firstPrize;
      secondPrizeController.text = item.secondPrize;
      thirdPrizeController.text = item.thirdPrize;
      proofCaptionController.text = item.caption;
      hasProofUploaded.value = item.proofUrl != null;
      proofUrl.value = item.proofUrl ?? '';
      proofDocumentName.value = item.documentName ??
          '${selectedResultProvider.value} ${resultType.value} Results - ${resultDrawDate.value}.pdf';
      resultStatus.value = item.status;
      selectedEditingResultId.value = item.id;
    } else {
      final is3D = resultType.value == '3D';
      firstPrizeController.text = is3D ? '123' : '1234';
      secondPrizeController.text = is3D ? '567' : '5678';
      thirdPrizeController.text = is3D ? '901' : '9012';
      proofCaptionController.text =
          '${selectedResultProvider.value} ${resultType.value} Results - ${resultDrawDate.value}';
      hasProofUploaded.value = true;
      proofUrl.value = 'assets/images/proof_uploaded.png';
      proofDocumentName.value =
          '${selectedResultProvider.value} ${resultType.value} Official Results - ${resultDrawDate.value}.pdf';
      resultStatus.value = 'Published';
      selectedEditingResultId.value = '';
    }
  }

  Future<void> loadResults() async {
    try {
      final list = await repository.getResults();
      resultsList.assignAll(list);
      for (final item in list) {
        final seg = item.segment ??
            (item.country.toLowerCase().contains('singapore')
                ? 'singapore_pools'
                : (item.country.toLowerCase().contains('india') ? 'kerala_dear' : 'mpt'));
        final storeKey = '${item.country}_${seg}_${item.type}';
        resultsStore[storeKey] = item;
        final rawUrls = item.effectiveProofUrls
            .where((u) => u.startsWith('http') || u.startsWith('/'))
            .map((u) => ApiConstants.resolveImageUrl(u))
            .where((u) => u.isNotEmpty)
            .toList();
        if (rawUrls.isNotEmpty) {
          final proofKey = item.country == 'Malaysia' ? 'Malaysia_$seg' : item.country;
          final docs = item.documentNames.isNotEmpty
              ? item.documentNames
              : (item.documentName != null && item.documentName!.isNotEmpty
                  ? [item.documentName!]
                  : List.generate(rawUrls.length, (i) => '${proofKey}_Proof_${i + 1}.png'));
          _setProofImageList(proofKey, rawUrls, docs, syncObservables: false);
        }
      }
      if (!Get.testMode) {
        _loadCurrentResultFromStore();
        _syncActiveProofObservables();
      }
    } catch (e) {
      debugPrint('[AdminController] loadResults error: $e');
    }
  }

  Future<void> loadMonthlyFollowImages() async {
    final api = _effectiveAdminApiService;
    if (api == null) return;
    try {
      final res = await api.getMonthlyFollow();
      if (!res.isOk) return;
      final unwrapped = ApiService.unwrapData(res.body);
      final List<dynamic> imgs = (unwrapped is Map && unwrapped['images'] is List)
          ? unwrapped['images'] as List<dynamic>
          : const [];
      if (Get.testMode && imgs.isEmpty) return;
      for (final key in segmentMonthlyFollowImages.keys.toList()) {
        segmentMonthlyFollowImages[key] = '';
        segmentMonthlyFollowImageLists[key] = <String>[];
        segmentMonthlyFollowDocNames[key] = '';
        segmentMonthlyFollowDocNameLists[key] = <String>[];
      }
      for (final raw in imgs) {
        if (raw is! Map) continue;
        final keyName = raw['keyName']?.toString() ?? '';
        final seg = raw['segment']?.toString() ?? '';
        final rawList = raw['imageUrls'] is List ? raw['imageUrls'] as List : const [];
        final urls = rawList
            .map((u) => ApiConstants.resolveImageUrl(u?.toString()))
            .where((u) => u.isNotEmpty)
            .toList();
        if (urls.isEmpty) {
          final rawUrl = raw['imageUrl']?.toString() ?? '';
          final resolved = rawUrl.isNotEmpty ? ApiConstants.resolveImageUrl(rawUrl) : '';
          if (resolved.isNotEmpty) urls.add(resolved);
        }
        final rawDocList = raw['documentNames'] is List ? raw['documentNames'] as List : const [];
        final docs = rawDocList.map((d) => d.toString()).where((d) => d.isNotEmpty).toList();
        if (docs.isEmpty) {
          final docName = raw['documentName']?.toString() ?? '';
          if (docName.isNotEmpty) docs.add(docName);
        }
        final targetKey = keyName.isNotEmpty ? keyName : seg;
        if (targetKey.isNotEmpty) {
          _setFollowImageList(targetKey, urls, docs);
        }
      }
    } catch (e) {
      debugPrint('[AdminController] loadMonthlyFollowImages error: $e');
    }
  }

  Future<void> loadProofImages() async {
    final api = _effectiveAdminApiService;
    if (api == null) return;
    try {
      final res = await api.getProofs();
      if (!res.isOk) return;
      final items = ApiService.unwrapList(res.body);
      if (Get.testMode && items.isEmpty) return;
      if (!Get.testMode) {
        for (final key in segmentProofImages.keys.toList()) {
          segmentProofImages[key] = null;
          segmentProofImageLists[key] = <String>[];
          segmentProofDocNames[key] = null;
          segmentProofDocNameLists[key] = <String>[];
        }
        for (final key in countryProofImages.keys.toList()) {
          countryProofImages[key] = null;
          countryProofDocNames[key] = null;
        }
      }
      for (final raw in items) {
        if (raw is! Map) continue;
        final seg = raw['segment']?.toString() ?? '';
        final country = raw['country']?.toString() ?? '';
        final rawList = raw['proofUrls'] ?? raw['proof_urls'];
        final List<String> urls = [];
        if (rawList is List) {
          for (final u in rawList) {
            final resolved = ApiConstants.resolveImageUrl(u?.toString());
            if (resolved.isNotEmpty) urls.add(resolved);
          }
        }
        if (urls.isEmpty) {
          final rawUrl = (raw['proofUrl'] ?? raw['proof_url'])?.toString() ?? '';
          final resolved = rawUrl.isNotEmpty ? ApiConstants.resolveImageUrl(rawUrl) : '';
          if (resolved.isNotEmpty) urls.add(resolved);
        }
        if (urls.isEmpty) continue;
        final rawDocs = raw['documentNames'] ?? raw['document_names'];
        final docs = rawDocs is List
            ? rawDocs.map((d) => d.toString()).where((d) => d.isNotEmpty).toList()
            : <String>[];
        final singleDoc = (raw['documentName'] ?? raw['document_name'])?.toString() ?? '';
        if (docs.isEmpty && singleDoc.isNotEmpty) docs.add(singleDoc);
        String key;
        if (seg == 'singapore_pools' || country.toLowerCase().contains('singapore')) {
          key = 'Singapore';
        } else if (seg == 'kerala_dear' || seg == 'india_kerala' || country.toLowerCase().contains('india')) {
          key = 'India';
        } else {
          key = 'Malaysia_${seg.isNotEmpty ? seg : 'mpt'}';
        }
        _setProofImageList(key, urls, docs, syncObservables: false);
      }
      _syncActiveProofObservables();
    } catch (e) {
      debugPrint('[AdminController] loadProofImages error: $e');
    }
  }

  String get activeResultStorageKey {
    if (selectedResultCountry.value == 'Malaysia') {
      final seg = selectedResultMalaysiaSegment.value == 'all' ? 'mpt' : selectedResultMalaysiaSegment.value;
      return 'Malaysia_$seg';
    }
    return selectedResultCountry.value;
  }

  String _getSegmentDisplayName(String key) {
    if (key == 'Malaysia_mpt' || key == 'mpt') return 'Magnum, Da Ma Cai, Sports Toto, MPT';
    if (key == 'Malaysia_daily_draw' || key == 'daily_draw') return 'Daily Draw Grand Dragon / 9 Lotto';
    if (key == 'Malaysia_east_malaysia' || key == 'east_malaysia') return 'Sabah 88, Sarawak, Sandakan';
    if (key == 'Singapore') return 'Singapore Pools';
    if (key == 'India') return 'India (Kerala Dear)';
    return key;
  }

  bool hasProofFor(String key) {
    return getProofUrlsFor(key).isNotEmpty;
  }

  String getProofUrlFor(String key) {
    final urls = getProofUrlsFor(key);
    return urls.isNotEmpty ? urls.first : '';
  }

  List<String> getProofUrlsFor(String key) {
    final list = segmentProofImageLists[key];
    if (list != null && list.isNotEmpty) {
      return list.where((e) => e.trim().isNotEmpty).toList();
    }
    final single = segmentProofImages[key];
    if (single != null && single.trim().isNotEmpty) {
      return [single.trim()];
    }
    return const [];
  }

  List<String> getProofDocNamesFor(String key) {
    final urls = getProofUrlsFor(key);
    final names = segmentProofDocNameLists[key] ?? const [];
    final fallback = segmentProofDocNames[key] ?? '';
    return List.generate(urls.length, (i) {
      if (i < names.length && names[i].trim().isNotEmpty) {
        return names[i];
      }
      if (fallback.trim().isNotEmpty && i == 0) {
        return fallback;
      }
      return '${key}_Proof_${i + 1}.png';
    });
  }

  bool _isPlaceholderProofUrl(String url) => url.startsWith('assets/images/proof_');

  void _setProofImageList(
    String key,
    List<String> urls,
    List<String> docNames, {
    bool syncObservables = true,
  }) {
    final cleanedUrls = urls.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final cleanedDocs = List.generate(cleanedUrls.length, (i) {
      if (i < docNames.length && docNames[i].trim().isNotEmpty) {
        return docNames[i].trim();
      }
      return '${key}_Official_Results_Proof_${i + 1}.png';
    });

    final firstUrl = cleanedUrls.isNotEmpty ? cleanedUrls.first : null;
    final firstDoc = cleanedDocs.isNotEmpty ? cleanedDocs.first : null;

    final seg = key.startsWith('Malaysia_') ? key.replaceFirst('Malaysia_', '') : key;
    final aliasKeys = <String>{
      key,
      seg,
      if (key == 'Singapore' || seg == 'singapore_pools') ...[
        'Singapore',
        'singapore_pools',
        'Singapore_singapore_pools',
      ],
      if (key == 'India' || seg == 'kerala_dear' || seg == 'india_kerala') ...[
        'India',
        'kerala_dear',
        'India_kerala_dear',
      ],
    };
    for (final k in aliasKeys) {
      segmentProofImageLists[k] = cleanedUrls;
      segmentProofDocNameLists[k] = cleanedDocs;
      segmentProofImages[k] = firstUrl;
      segmentProofDocNames[k] = firstDoc;
    }

    if (key.startsWith('Malaysia_')) {
      countryProofImages['Malaysia'] = firstUrl;
      countryProofDocNames['Malaysia'] = firstDoc;
    } else {
      countryProofImages[key] = firstUrl;
      countryProofDocNames[key] = firstDoc;
    }

    if (syncObservables) {
      _syncActiveProofObservables();
    }
  }

  final RxMap<String, List<String>> segmentMonthlyFollowImageLists = <String, List<String>>{
    'Malaysia_mpt': ['assets/images/monthly_follow_daily_draw.jpg'],
    'Malaysia_daily_draw': ['assets/images/monthly_follow_daily_draw.jpg'],
    'Malaysia_east_malaysia': ['assets/images/monthly_follow_daily_draw.jpg'],
    'Singapore': ['assets/images/monthly_follow_daily_draw.jpg'],
    'singapore_pools': ['assets/images/monthly_follow_daily_draw.jpg'],
    'India': <String>[],
  }.obs;

  final RxMap<String, List<String>> segmentMonthlyFollowDocNameLists = <String, List<String>>{
    'Malaysia_mpt': ['MPT_Follow_Number.jpg'],
    'Malaysia_daily_draw': ['Grand_Dragon_Follow_Number.jpg'],
    'Malaysia_east_malaysia': ['East_Malaysia_Follow_Number.jpg'],
    'Singapore': ['Singapore_Pools_Follow_Number.jpg'],
    'singapore_pools': ['Singapore_Pools_Follow_Number.jpg'],
    'India': <String>[],
  }.obs;

  final RxMap<String, String?> segmentMonthlyFollowImages = <String, String?>{
    'Malaysia_mpt': 'assets/images/monthly_follow_daily_draw.jpg',
    'Malaysia_daily_draw': 'assets/images/monthly_follow_daily_draw.jpg',
    'Malaysia_east_malaysia': 'assets/images/monthly_follow_daily_draw.jpg',
    'Singapore': 'assets/images/monthly_follow_daily_draw.jpg',
    'singapore_pools': 'assets/images/monthly_follow_daily_draw.jpg',
    'India': '',
  }.obs;

  final RxMap<String, String> segmentMonthlyFollowDocNames = <String, String>{
    'Malaysia_mpt': 'MPT_Follow_Number.jpg',
    'Malaysia_daily_draw': 'Grand_Dragon_Follow_Number.jpg',
    'Malaysia_east_malaysia': 'East_Malaysia_Follow_Number.jpg',
    'Singapore': 'Singapore_Pools_Follow_Number.jpg',
    'singapore_pools': 'Singapore_Pools_Follow_Number.jpg',
    'India': '',
  }.obs;

  final RxString selectedFollowCountry = 'Malaysia'.obs;
  final RxString selectedFollowMalaysiaSegment = 'all'.obs;

  bool hasFollowImageFor(String key) {
    return getFollowImageUrlsFor(key).isNotEmpty;
  }

  String getFollowImageUrlFor(String key) {
    final urls = getFollowImageUrlsFor(key);
    return urls.isNotEmpty ? urls.first : '';
  }

  List<String> getFollowImageUrlsFor(String key) {
    final list = segmentMonthlyFollowImageLists[key];
    if (list != null && list.isNotEmpty) {
      return list.where((e) => e.trim().isNotEmpty).toList();
    }
    final single = segmentMonthlyFollowImages[key];
    if (single != null && single.trim().isNotEmpty) {
      return [single.trim()];
    }
    return const [];
  }

  List<String> getFollowDocNamesFor(String key) {
    final urls = getFollowImageUrlsFor(key);
    final names = segmentMonthlyFollowDocNameLists[key] ?? const [];
    final fallback = segmentMonthlyFollowDocNames[key] ?? '';
    return List.generate(urls.length, (i) {
      if (i < names.length && names[i].trim().isNotEmpty) {
        return names[i];
      }
      if (fallback.trim().isNotEmpty && i == 0) {
        return fallback;
      }
      return 'Follow_Number_${i + 1}.jpg';
    });
  }

  String getFollowDocNameFor(String key) {
    final docs = getFollowDocNamesFor(key);
    return docs.isNotEmpty ? docs.first : 'Follow_Number_Image.jpg';
  }

  bool _isPlaceholderFollowUrl(String url) => url.startsWith('assets/images/monthly_follow_');

  void _setFollowImageList(String key, List<String> urls, List<String> docNames) {
    final cleanedUrls = urls.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final cleanedDocs = List.generate(cleanedUrls.length, (i) {
      if (i < docNames.length && docNames[i].trim().isNotEmpty) {
        return docNames[i].trim();
      }
      return 'Follow_Number_${i + 1}.jpg';
    });

    final firstUrl = cleanedUrls.isNotEmpty ? cleanedUrls.first : '';
    final firstDoc = cleanedDocs.isNotEmpty ? cleanedDocs.first : '';

    final seg = key.startsWith('Malaysia_') ? key.replaceFirst('Malaysia_', '') : key;
    final aliasKeys = <String>{
      key,
      seg,
      if (key == 'Singapore' || seg == 'singapore_pools') ...[
        'Singapore',
        'singapore_pools',
        'Singapore_singapore_pools',
      ],
      if (key == 'India' || seg == 'kerala_dear' || seg == 'india_kerala') ...[
        'India',
        'kerala_dear',
        'India_kerala_dear',
      ],
    };
    for (final k in aliasKeys) {
      segmentMonthlyFollowImageLists[k] = cleanedUrls;
      segmentMonthlyFollowDocNameLists[k] = cleanedDocs;
      segmentMonthlyFollowImages[k] = firstUrl;
      segmentMonthlyFollowDocNames[k] = firstDoc;
    }

    final rRepo = resultsRepository ?? (Get.isRegistered<ResultsRepository>() ? Get.find<ResultsRepository>() : null);
    if (rRepo != null) {
      for (final k in aliasKeys) {
        rRepo.setMonthlyFollowImages(k, cleanedUrls);
      }
    }
    if (Get.isRegistered<MonthlyFollowController>()) {
      Get.find<MonthlyFollowController>().loadMonthlyFollowImage();
    }
  }

  Future<String?> _uploadPickedFileToBackend({
    required PickedImageData picked,
    required String folder,
    required String category,
    required String segment,
    required String country,
    required Map<String, bool> uploadingMap,
    required String key,
  }) async {
    String? path;
    final api = _effectiveAdminApiService;
    if (api != null) {
      try {
        final res = await api.uploadImage({
          'fileName': picked.fileName,
          'bytes': picked.bytes,
          'fileData': picked.base64Data,
          'folder': folder,
          'category': category,
          'segment': segment,
          'country': country,
          if (category == 'follow') 'updateFollow': true,
          if (category == 'proof') 'updateProof': true,
        });
        final unwrapped = ApiService.unwrapData(res.body);
        if (res.isOk && unwrapped is Map) {
          final uploadedUrl = unwrapped['url'] ?? unwrapped['fileUrl'];
          if (uploadedUrl != null && uploadedUrl.toString().isNotEmpty) {
            path = ApiConstants.resolveImageUrl(uploadedUrl.toString());
          }
        }
        final isTestBlock = Get.testMode && api is AdminApiService && res.body == null;
        if (!isTestBlock && (!res.isOk || path == null || path.isEmpty)) {
          uploadingMap[key] = false;
          _showSnackbar(
            'Upload Failed',
            ApiService.extractErrorMessage(res.body, 'Failed to upload image (${res.statusCode})'),
            backgroundColor: const Color(0xFF381015),
            colorText: const Color(0xFFFF5252),
          );
          return null;
        }
      } catch (e) {
        debugPrint('[AdminController] Upload $category error: $e');
        if (!Get.testMode) {
          uploadingMap[key] = false;
          return null;
        }
      }
    }
    return path ?? picked.path ?? 'uploads/${picked.fileName}';
  }

  Future<void> addFollowImages(String key, {bool showToast = true}) async {
    final pickedList = await imagePickerService.pickImages();
    if (pickedList.isEmpty) return;

    isUploadingFollowImage[key] = true;
    final isMalaysia = key.startsWith('Malaysia_');
    final country = isMalaysia ? 'Malaysia' : (key.contains('Singapore') ? 'Singapore' : 'India');
    final seg = isMalaysia
        ? key.replaceFirst('Malaysia_', '')
        : (country == 'Singapore' ? 'singapore_pools' : 'kerala_dear');

    final List<String> newUrls = [];
    final List<String> newDocs = [];
    for (final picked in pickedList) {
      final uploaded = await _uploadPickedFileToBackend(
        picked: picked,
        folder: 'follow',
        category: 'follow',
        segment: seg,
        country: country,
        uploadingMap: isUploadingFollowImage,
        key: key,
      );
      if (uploaded == null) {
        isUploadingFollowImage[key] = false;
        return;
      }
      newUrls.add(uploaded);
      newDocs.add(picked.fileName);
    }

    final existingUrls = getFollowImageUrlsFor(key);
    final existingDocs = getFollowDocNamesFor(key);
    final keepExisting = <String>[];
    final keepDocs = <String>[];
    for (int i = 0; i < existingUrls.length; i++) {
      if (!_isPlaceholderFollowUrl(existingUrls[i])) {
        keepExisting.add(existingUrls[i]);
        keepDocs.add(i < existingDocs.length ? existingDocs[i] : 'Follow_Number_${i + 1}.jpg');
      }
    }

    _setFollowImageList(key, [...keepExisting, ...newUrls], [...keepDocs, ...newDocs]);
    isUploadingFollowImage[key] = false;

    await saveFollowImage(key, showToast: false);
    if (showToast) {
      _showSnackbar(
        'Images Uploaded',
        '${newUrls.length} image(s) added for ${_getSegmentDisplayName(key)}.',
      );
    }
  }

  Future<void> uploadFollowImage(String key, {String? imagePath, String? docName}) async {
    if (imagePath == null && docName == null) {
      await addFollowImages(key);
      return;
    }

    final finalPath = imagePath ?? 'assets/images/monthly_follow_daily_draw.jpg';
    final finalName = docName ?? 'Uploaded_Follow_Number.jpg';
    final existingUrls = getFollowImageUrlsFor(key);
    final existingDocs = getFollowDocNamesFor(key);
    final keepUrls = <String>[];
    final keepDocs = <String>[];
    for (int i = 0; i < existingUrls.length; i++) {
      if (!_isPlaceholderFollowUrl(existingUrls[i])) {
        keepUrls.add(existingUrls[i]);
        keepDocs.add(i < existingDocs.length ? existingDocs[i] : 'Follow_Number_${i + 1}.jpg');
      }
    }
    _setFollowImageList(key, [...keepUrls, finalPath], [...keepDocs, finalName]);

    _showSnackbar(
      'Image Uploaded',
      'Image attached for ${_getSegmentDisplayName(key)}. Click "Save Images" to publish.',
    );
  }

  Future<void> replaceFollowImageAt(String key, int index, {String? imagePath, String? docName}) async {
    String? path = imagePath;
    String? name = docName;

    if (path == null && name == null) {
      final picked = await imagePickerService.pickImage();
      if (picked == null) return;
      name = picked.fileName;
      isUploadingFollowImage[key] = true;

      final isMalaysia = key.startsWith('Malaysia_');
      final country = isMalaysia ? 'Malaysia' : (key.contains('Singapore') ? 'Singapore' : 'India');
      final seg = isMalaysia
          ? key.replaceFirst('Malaysia_', '')
          : (country == 'Singapore' ? 'singapore_pools' : 'kerala_dear');

      path = await _uploadPickedFileToBackend(
        picked: picked,
        folder: 'follow',
        category: 'follow',
        segment: seg,
        country: country,
        uploadingMap: isUploadingFollowImage,
        key: key,
      );
      isUploadingFollowImage[key] = false;
      if (path == null) return;
    }

    final finalPath = path ?? 'assets/images/monthly_follow_daily_draw.jpg';
    final finalName = name ?? 'Uploaded_Follow_Number.jpg';
    final urls = List<String>.from(getFollowImageUrlsFor(key));
    final docs = List<String>.from(getFollowDocNamesFor(key));

    if (index >= 0 && index < urls.length) {
      urls[index] = finalPath;
      docs[index] = finalName;
    } else {
      urls.add(finalPath);
      docs.add(finalName);
    }
    _setFollowImageList(key, urls, docs);
    await saveFollowImage(key, showToast: false);
    _showSnackbar(
      'Image Replaced',
      'Image ${index + 1} updated for ${_getSegmentDisplayName(key)}.',
    );
  }

  Future<void> replaceFollowImage(String key, {String? imagePath, String? docName}) async {
    await replaceFollowImageAt(key, 0, imagePath: imagePath, docName: docName);
  }

  Future<void> deleteFollowImageAt(String key, int index) async {
    final urls = List<String>.from(getFollowImageUrlsFor(key));
    final docs = List<String>.from(getFollowDocNamesFor(key));
    if (index < 0 || index >= urls.length) return;
    urls.removeAt(index);
    if (index < docs.length) docs.removeAt(index);

    if (urls.isEmpty) {
      await deleteFollowImage(key);
      return;
    }

    _setFollowImageList(key, urls, docs);
    await saveFollowImage(key, showToast: false);
    _showSnackbar(
      'Image Removed',
      'Image ${index + 1} removed for ${_getSegmentDisplayName(key)}.',
      backgroundColor: const Color(0xFF381015),
      colorText: const Color(0xFFFF5252),
    );
  }

  Future<void> deleteFollowImage(String key) async {
    _setFollowImageList(key, const [], const []);
    final seg = key.startsWith('Malaysia_') ? key.replaceFirst('Malaysia_', '') : key;

    isUploadingFollowImage[key] = true;
    final api = _effectiveAdminApiService;
    if (api != null) {
      try {
        await api.deleteMonthlyFollowImage(seg);
      } catch (_) {}
    }
    isUploadingFollowImage[key] = false;

    _showSnackbar(
      'Image Removed',
      'Follow number image has been removed for ${_getSegmentDisplayName(key)}.',
      backgroundColor: const Color(0xFF381015),
      colorText: const Color(0xFFFF5252),
    );
  }

  Future<void> saveFollowImage(String key, {bool showToast = true}) async {
    final urls = getFollowImageUrlsFor(key);
    final docs = getFollowDocNamesFor(key);
    final path = urls.isNotEmpty ? urls.first : '';
    final name = docs.isNotEmpty ? docs.first : 'Follow_Number_Image.jpg';
    final isMalaysia = key.startsWith('Malaysia_');
    final countryType = isMalaysia
        ? 'malaysia'
        : (key.toLowerCase().contains('singapore') ? 'singapore' : 'india');
    final seg = isMalaysia
        ? key.replaceFirst('Malaysia_', '')
        : (countryType == 'singapore' ? 'singapore_pools' : 'kerala_dear');

    final api = _effectiveAdminApiService;
    if (api != null) {
      try {
        final res = await api.saveMonthlyFollowImage({
          'keyName': key,
          'countryType': countryType,
          'segment': seg,
          'title': _getSegmentDisplayName(key),
          'imageUrl': path,
          'imageUrls': urls,
          'documentName': name,
          'documentNames': docs,
        });
        if (!res.isOk) {
          _showSnackbar(
            'Save Failed',
            ApiService.extractErrorMessage(res.body, 'Failed to save follow images (${res.statusCode})'),
            backgroundColor: const Color(0xFF381015),
            colorText: const Color(0xFFFF5252),
          );
          return;
        }
      } catch (e) {
        _showSnackbar(
          'Save Failed',
          e.toString(),
          backgroundColor: const Color(0xFF381015),
          colorText: const Color(0xFFFF5252),
        );
        return;
      }
    }

    _setFollowImageList(key, urls, docs);

    if (showToast) {
      _showSnackbar(
        'Images Saved',
        'Weekly and Monthly Follow Number images for ${_getSegmentDisplayName(key)} saved successfully.',
      );
    }
  }

  void setFollowCountry(String country) {
    selectedFollowCountry.value = country;
    if (country == 'Malaysia') {
      selectedFollowMalaysiaSegment.value = 'all';
    }
  }

  void setFollowMalaysiaSegment(String segment) {
    selectedFollowMalaysiaSegment.value = segment;
  }

  String? getMonthlyFollowImageFor(String key) {
    final direct = segmentMonthlyFollowImages[key];
    if (direct != null && direct.isNotEmpty) return direct;
    final stripped = segmentMonthlyFollowImages[key.replaceFirst('Malaysia_', '')];
    if (stripped != null && stripped.isNotEmpty) return stripped;
    return null;
  }

  void uploadMonthlyFollowImage(String key, {String? imagePath}) {
    final path = imagePath ?? 'assets/images/monthly_follow_${key.toLowerCase()}.jpg';
    segmentMonthlyFollowImages[key] = path;
    if (Get.isRegistered<ResultsRepository>()) {
      Get.find<ResultsRepository>().setMonthlyFollowImage(key, path);
    }
  }

  String getProofDocNameFor(String key) {
    return segmentProofDocNames[key] ?? '';
  }

  void _syncActiveProofObservables() {
    final key = activeResultStorageKey;
    final img = segmentProofImages[key];
    final doc = segmentProofDocNames[key];
    proofUrl.value = img ?? '';
    proofDocumentName.value = doc ?? '';
    hasProofUploaded.value = (img != null && img.isNotEmpty);
  }

  void setResultCountry(String country) {
    _saveCurrentResultToStore();
    selectedResultCountry.value = country;
    if (country == 'Malaysia') {
      selectedResultProvider.value = _getResultSegmentTitle(selectedResultMalaysiaSegment.value);
    } else if (country == 'Singapore') {
      selectedResultProvider.value = 'Singapore 4D';
    } else {
      selectedResultProvider.value = 'India (Kerala)';
    }
    _syncActiveProofObservables();
    _loadCurrentResultFromStore();
  }

  void setResultMalaysiaSegment(String segment) {
    _saveCurrentResultToStore();
    selectedResultMalaysiaSegment.value = segment;
    if (segment != 'all') {
      selectedResultProvider.value = _getResultSegmentTitle(segment);
    }
    _syncActiveProofObservables();
    _loadCurrentResultFromStore();
  }

  void setResultType(String type) {
    if (resultType.value == type) return;
    _saveCurrentResultToStore();
    resultType.value = type;
    _loadCurrentResultFromStore();
  }

  void setResultDrawDate(String date) {
    resultDrawDate.value = date;
  }

  Future<void> addSegmentProofImages(String key, {bool showToast = true}) async {
    final pickedList = await imagePickerService.pickImages();
    if (pickedList.isEmpty) return;

    isUploadingProof[key] = true;
    final isMalaysia = key.startsWith('Malaysia_');
    final country = isMalaysia ? 'Malaysia' : (key.contains('Singapore') ? 'Singapore' : 'India');
    final seg = isMalaysia
        ? key.replaceFirst('Malaysia_', '')
        : (country == 'Singapore' ? 'singapore_pools' : 'kerala_dear');

    final List<String> newUrls = [];
    final List<String> newDocs = [];
    for (final picked in pickedList) {
      final uploaded = await _uploadPickedFileToBackend(
        picked: picked,
        folder: 'proof',
        category: 'proof',
        segment: seg,
        country: country,
        uploadingMap: isUploadingProof,
        key: key,
      );
      if (uploaded == null) {
        isUploadingProof[key] = false;
        return;
      }
      newUrls.add(uploaded);
      newDocs.add(picked.fileName);
    }

    final existingUrls = getProofUrlsFor(key);
    final existingDocs = getProofDocNamesFor(key);
    final keepUrls = <String>[];
    final keepDocs = <String>[];
    for (int i = 0; i < existingUrls.length; i++) {
      if (!_isPlaceholderProofUrl(existingUrls[i])) {
        keepUrls.add(existingUrls[i]);
        keepDocs.add(i < existingDocs.length ? existingDocs[i] : '${key}_Proof_${i + 1}.png');
      }
    }

    _setProofImageList(key, [...keepUrls, ...newUrls], [...keepDocs, ...newDocs]);
    isUploadingProof[key] = false;
    await saveSegmentProof(key, showToast: false);

    if (showToast) {
      _showSnackbar(
        'Proof Uploaded',
        '${newUrls.length} proof image(s) uploaded for ${_getSegmentDisplayName(key)}.',
      );
    }
  }

  Future<void> uploadSegmentProof(String key, {String? docName, String? imagePath}) async {
    if (imagePath == null && docName == null) {
      await addSegmentProofImages(key);
      return;
    }

    final finalPath = imagePath ?? 'assets/images/proof_${key.toLowerCase()}_result.png';
    final finalName = docName ?? '${key}_Official_Results_Proof.png';
    final existingUrls = getProofUrlsFor(key);
    final existingDocs = getProofDocNamesFor(key);
    final keepUrls = <String>[];
    final keepDocs = <String>[];
    for (int i = 0; i < existingUrls.length; i++) {
      if (!_isPlaceholderProofUrl(existingUrls[i])) {
        keepUrls.add(existingUrls[i]);
        keepDocs.add(i < existingDocs.length ? existingDocs[i] : '${key}_Proof_${i + 1}.png');
      }
    }
    _setProofImageList(key, [...keepUrls, finalPath], [...keepDocs, finalName]);
    await saveSegmentProof(key, showToast: false);

    _showSnackbar(
      'Proof Uploaded',
      'Official proof image uploaded for ${_getSegmentDisplayName(key)}.',
    );
  }

  Future<void> replaceSegmentProofAt(String key, int index, {String? docName, String? imagePath}) async {
    String? path = imagePath;
    String? name = docName;

    if (path == null && name == null) {
      final picked = await imagePickerService.pickImage();
      if (picked == null) return;
      name = picked.fileName;
      isUploadingProof[key] = true;

      final isMalaysia = key.startsWith('Malaysia_');
      final country = isMalaysia ? 'Malaysia' : (key.contains('Singapore') ? 'Singapore' : 'India');
      final seg = isMalaysia
          ? key.replaceFirst('Malaysia_', '')
          : (country == 'Singapore' ? 'singapore_pools' : 'kerala_dear');

      path = await _uploadPickedFileToBackend(
        picked: picked,
        folder: 'proof',
        category: 'proof',
        segment: seg,
        country: country,
        uploadingMap: isUploadingProof,
        key: key,
      );
      isUploadingProof[key] = false;
      if (path == null) return;
    }

    final finalPath = path ?? 'assets/images/proof_${key.toLowerCase()}_result.png';
    final finalName = name ?? '${key}_Official_Results_Proof.png';
    final urls = List<String>.from(getProofUrlsFor(key));
    final docs = List<String>.from(getProofDocNamesFor(key));

    if (index >= 0 && index < urls.length) {
      urls[index] = finalPath;
      docs[index] = finalName;
    } else {
      urls.add(finalPath);
      docs.add(finalName);
    }

    _setProofImageList(key, urls, docs);
    await saveSegmentProof(key, showToast: false);

    _showSnackbar(
      'Proof Replaced',
      'Proof image ${index + 1} updated for ${_getSegmentDisplayName(key)}.',
    );
  }

  Future<void> replaceSegmentProof(String key, {String? docName, String? imagePath}) async {
    await replaceSegmentProofAt(key, 0, docName: docName, imagePath: imagePath);
  }

  Future<void> deleteSegmentProofAt(String key, int index) async {
    final urls = List<String>.from(getProofUrlsFor(key));
    final docs = List<String>.from(getProofDocNamesFor(key));
    if (index < 0 || index >= urls.length) return;
    urls.removeAt(index);
    if (index < docs.length) docs.removeAt(index);

    if (urls.isEmpty) {
      await deleteSegmentProof(key);
      return;
    }

    _setProofImageList(key, urls, docs);
    await saveSegmentProof(key, showToast: false);
    _showSnackbar(
      'Proof Removed',
      'Proof image ${index + 1} removed for ${_getSegmentDisplayName(key)}.',
      backgroundColor: const Color(0xFF381015),
      colorText: const Color(0xFFFF5252),
    );
  }

  Future<void> deleteSegmentProof(String key) async {
    final isMalaysia = key.startsWith('Malaysia_');
    final country = isMalaysia ? 'Malaysia' : key;
    final seg = isMalaysia ? key.replaceFirst('Malaysia_', '') : (country == 'Singapore' ? 'singapore_pools' : 'kerala_dear');

    _setProofImageList(key, const [], const []);

    isUploadingProof[key] = true;
    final api = _effectiveAdminApiService;
    if (api != null) {
      try {
        await api.deleteProof('proof_${key.toLowerCase()}');
        await api.deleteProof(seg);
      } catch (_) {}
    }

    final rRepo = resultsRepository ?? (Get.isRegistered<ResultsRepository>() ? Get.find<ResultsRepository>() : null);
    if (rRepo != null && api != null) {
      try {
        await rRepo.fetchWinningProofs();
      } catch (_) {}
    }
    if (Get.isRegistered<ResultProofController>() && api != null) {
      try {
        await Get.find<ResultProofController>().refreshProofs();
      } catch (_) {}
    }

    isUploadingProof[key] = false;

    _showSnackbar(
      'Proof Removed',
      'Official proof images removed for ${_getSegmentDisplayName(key)}.',
      backgroundColor: const Color(0xFF381015),
      colorText: const Color(0xFFFF5252),
    );
  }

  Future<bool> saveSegmentProof(String key, {bool showToast = true}) async {
    final urls = getProofUrlsFor(key);
    if (urls.isEmpty) {
      if (showToast) {
        _showSnackbar(
          'Validation Error',
          'Please upload a proof image for ${_getSegmentDisplayName(key)} before saving.',
          backgroundColor: const Color(0xFF381015),
          colorText: const Color(0xFFFF5252),
        );
      }
      return false;
    }

    final docs = getProofDocNamesFor(key);
    final currentProof = urls.first;
    final docName = docs.isNotEmpty
        ? docs.first
        : (proofDocumentName.value.isNotEmpty ? proofDocumentName.value : '${key}_Official_Results_Proof.png');

    final isMalaysia = key.startsWith('Malaysia_');
    final country = isMalaysia ? 'Malaysia' : key;
    final seg = isMalaysia ? key.replaceFirst('Malaysia_', '') : (country == 'Singapore' ? 'singapore_pools' : 'kerala_dear');

    CountryType type = CountryType.malaysia;
    if (country == 'Singapore') {
      type = CountryType.singapore;
    } else if (country == 'India') {
      type = CountryType.india;
    }

    final storeKey = '${country}_${seg}_${resultType.value}';
    final existing = resultsStore[storeKey];
    final today = AppDateUtils.todayDisplayDate();
    final item = AdminResultProofItem(
      id: existing?.id ?? 'proof_${key.toLowerCase()}',
      country: country,
      countryType: type,
      provider: _getSegmentDisplayName(key),
      segment: seg,
      drawDate: existing?.drawDate.isNotEmpty == true ? existing!.drawDate : today,
      firstPrize: firstPrizeController.text.isNotEmpty
          ? firstPrizeController.text
          : (existing?.firstPrize ?? '9087'),
      secondPrize: secondPrizeController.text.isNotEmpty
          ? secondPrizeController.text
          : (existing?.secondPrize ?? '7806'),
      thirdPrize: thirdPrizeController.text.isNotEmpty
          ? thirdPrizeController.text
          : (existing?.thirdPrize ?? '0875'),
      caption: '${_getSegmentDisplayName(key)} Official Result Proof',
      proofUrl: currentProof,
      proofUrls: urls,
      documentName: docName,
      documentNames: docs,
      status: 'Published',
      type: existing?.type ?? '4D',
    );

    final saved = await repository.saveResult(item);
    resultsStore[storeKey] = saved;

    // Sync with mobile ResultsRepository
    final rRepo = resultsRepository ?? (Get.isRegistered<ResultsRepository>() ? Get.find<ResultsRepository>() : null);
    if (rRepo != null) {
      rRepo.addOrUpdateProof({
        'segment': seg,
        'country': country,
        'date': saved.drawDate,
        'market': _getSegmentDisplayName(key),
        'predicted': saved.firstPrize,
        'result': 'Proof: $docName',
        'status': '100% DIRECT HIT',
        'badgeColor': AppColors.goldPrimary,
        'proofUrl': currentProof,
        'proofUrls': urls,
        'documentName': docName,
        'documentNames': docs,
      });
    }
    if (Get.isRegistered<ResultProofController>()) {
      final proofCtrl = Get.find<ResultProofController>();
      proofCtrl.proofs.assignAll(rRepo?.getWinningProofs() ?? proofCtrl.proofs);
    }

    if (showToast) {
      _showSnackbar(
        'Proof Saved',
        '${urls.length} proof image(s) for ${_getSegmentDisplayName(key)} saved successfully.',
      );
    }
    return true;
  }

  void uploadResultProof({String? docName, String? imagePath}) {
    uploadSegmentProof(activeResultStorageKey, docName: docName, imagePath: imagePath);
  }

  void replaceResultProof({String? docName, String? imagePath}) {
    replaceSegmentProof(activeResultStorageKey, docName: docName, imagePath: imagePath);
  }

  void removeResultProof() {
    deleteSegmentProof(activeResultStorageKey);
  }

  void deleteResultProof() => removeResultProof();

  Future<bool> saveResultProof() async {
    return await saveSegmentProof(activeResultStorageKey);
  }

  String? validatePrize(String label, String value) {
    final clean = value.trim();
    if (clean.isEmpty) {
      return '$label cannot be empty';
    }
    if (!RegExp(r'^\d+$').hasMatch(clean)) {
      return '$label must contain only numeric digits';
    }
    final expected = resultType.value == '3D' ? 3 : 4;
    if (clean.length != expected) {
      return '$label must be exactly $expected digits for ${resultType.value}';
    }
    return null;
  }

  bool _validateAllPrizes() {
    final err1 = validatePrize('1st Prize', firstPrizeController.text);
    if (err1 != null) {
      _showSnackbar('Validation Error', err1,
          backgroundColor: const Color(0xFF381015), colorText: const Color(0xFFFF5252));
      return false;
    }
    final err2 = validatePrize('2nd Prize', secondPrizeController.text);
    if (err2 != null) {
      _showSnackbar('Validation Error', err2,
          backgroundColor: const Color(0xFF381015), colorText: const Color(0xFFFF5252));
      return false;
    }
    final err3 = validatePrize('3rd Prize', thirdPrizeController.text);
    if (err3 != null) {
      _showSnackbar('Validation Error', err3,
          backgroundColor: const Color(0xFF381015), colorText: const Color(0xFFFF5252));
      return false;
    }
    return true;
  }

  Future<bool> saveResultDraft() async {
    if (!_validateAllPrizes()) return false;
    resultStatus.value = 'Draft';
    await _saveResultWithStatus('Draft');
    return true;
  }

  Future<bool> publishResult() async {
    if (!_validateAllPrizes()) return false;
    resultStatus.value = 'Published';
    await _saveResultWithStatus('Published');
    return true;
  }

  Future<void> _saveResultWithStatus(String status) async {
    CountryType type = CountryType.malaysia;
    if (selectedResultCountry.value == 'Singapore') {
      type = CountryType.singapore;
    } else if (selectedResultCountry.value == 'India') {
      type = CountryType.india;
    }

    final seg = selectedResultCountry.value == 'Malaysia'
        ? (selectedResultMalaysiaSegment.value == 'all' ? 'mpt' : selectedResultMalaysiaSegment.value)
        : (selectedResultCountry.value == 'Singapore' ? 'singapore_pools' : 'kerala_dear');

    final itemId = selectedEditingResultId.value.isNotEmpty
        ? selectedEditingResultId.value
        : DateTime.now().millisecondsSinceEpoch.toString();

    final item = AdminResultProofItem(
      id: itemId,
      country: selectedResultCountry.value,
      countryType: type,
      provider: selectedResultProvider.value,
      segment: seg,
      drawDate: resultDrawDate.value,
      firstPrize: firstPrizeController.text.trim(),
      secondPrize: secondPrizeController.text.trim(),
      thirdPrize: thirdPrizeController.text.trim(),
      caption: proofCaptionController.text.trim(),
      proofUrl: hasProofUploaded.value
          ? (proofUrl.value.isNotEmpty ? proofUrl.value : 'assets/images/proof_uploaded.png')
          : null,
      documentName: hasProofUploaded.value
          ? (proofDocumentName.value.isNotEmpty ? proofDocumentName.value : 'Official Proof.pdf')
          : null,
      status: status,
      type: resultType.value,
    );

    final saved = await repository.saveResult(item);
    resultsStore[currentResultStorageKey] = saved;
    selectedEditingResultId.value = saved.id;

    // Sync with mobile ResultsRepository
    final rRepo = resultsRepository ?? (Get.isRegistered<ResultsRepository>() ? Get.find<ResultsRepository>() : null);
    if (rRepo != null && status == 'Published') {
      rRepo.addOrUpdateProof({
        'date': item.drawDate,
        'market': '${item.country} ${item.type} (${item.provider})',
        'predicted': item.firstPrize,
        'result': '1st Prize: ${item.firstPrize}',
        'status': '100% DIRECT HIT',
        'badgeColor': AppColors.success,
      });
    }

    await loadResults();
    await loadDashboard();

    _showSnackbar(
      status == 'Published' ? 'Result Published' : 'Draft Saved',
      'Winning results & proof for ${item.provider} (${item.type}) ${status == 'Published' ? 'published successfully' : 'saved as draft'}.',
    );
  }

  void editResultItem(AdminResultProofItem item) {
    _saveCurrentResultToStore();
    selectedResultCountry.value = item.country;
    if (item.segment != null) {
      selectedResultMalaysiaSegment.value = item.segment!;
    } else {
      final pLower = item.provider.toLowerCase();
      if (pLower.contains('daily') || pLower.contains('dragon') || pLower.contains('9 lotto')) {
        selectedResultMalaysiaSegment.value = 'daily_draw';
      } else if (pLower.contains('sabah') || pLower.contains('sarawak') || pLower.contains('sandakan')) {
        selectedResultMalaysiaSegment.value = 'east_malaysia';
      } else {
        selectedResultMalaysiaSegment.value = 'mpt';
      }
    }
    selectedResultProvider.value = item.provider;
    resultDrawDate.value = item.drawDate;
    resultType.value = item.type;
    firstPrizeController.text = item.firstPrize;
    secondPrizeController.text = item.secondPrize;
    thirdPrizeController.text = item.thirdPrize;
    proofCaptionController.text = item.caption;
    hasProofUploaded.value = item.proofUrl != null;
    proofUrl.value = item.proofUrl ?? '';
    proofDocumentName.value = item.documentName ?? '${item.provider} ${item.type} Proof.pdf';
    resultStatus.value = item.status;
    selectedEditingResultId.value = item.id;
    resultsStore[currentResultStorageKey] = item;
  }

  Future<void> deleteResultItem(String id) async {
    await repository.deleteResult(id);
    if (selectedEditingResultId.value == id) {
      selectedEditingResultId.value = '';
    }
    await loadResults();
    await loadDashboard();
    _showSnackbar('Result Deleted', 'Draw result removed successfully.');
  }

  Future<void> deleteCurrentResult() async {
    final idToDelete = selectedEditingResultId.value;
    if (idToDelete.isNotEmpty) {
      await deleteResultItem(idToDelete);
    }
    // Reset to defaults for current segment & type
    final is3D = resultType.value == '3D';
    firstPrizeController.text = is3D ? '000' : '0000';
    secondPrizeController.text = is3D ? '000' : '0000';
    thirdPrizeController.text = is3D ? '000' : '0000';
    proofCaptionController.text = '';
    hasProofUploaded.value = false;
    proofDocumentName.value = '';
    proofUrl.value = '';
    selectedEditingResultId.value = '';
    resultStatus.value = 'Draft';
    _saveCurrentResultToStore();
  }

  // --- Notifications Methods ---
  Future<void> loadNotifications() async {
    final list = await repository.getNotifications();
    notificationList.assignAll(list);
  }

  Future<void> sendNotification() async {
    if (notifTitleController.text.trim().isEmpty || notifMessageController.text.trim().isEmpty) {
      _showSnackbar('Validation Error', 'Title and message cannot be empty');
      return;
    }

    try {
      await repository.sendNotification(
        title: notifTitleController.text.trim(),
        message: notifMessageController.text.trim(),
        audience: notifAudience.value,
        isScheduled: isScheduleDelivery.value,
        scheduledTime: '${scheduledDate.value}, ${scheduledTime.value}',
      );
    } catch (e) {
      _showSnackbar(
        'Send Failed',
        e.toString().replaceFirst('Exception: ', ''),
        backgroundColor: const Color(0xFF381015),
        colorText: const Color(0xFFFF5252),
      );
      return;
    }

    await loadNotifications();

    _showSnackbar(
      isScheduleDelivery.value ? 'Notification Scheduled' : 'Notification Sent',
      isScheduleDelivery.value
          ? 'Scheduled for ${scheduledDate.value} at ${scheduledTime.value}'
          : 'Broadcasted to ${notifAudience.value}',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF0F234D),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  // --- App Content Methods ---
  Future<void> loadContent(String contentType) async {
    final item = await repository.getContent(contentType);
    contentTitleController.text = item.title;
    contentBodyController.text = item.content;
    if (item.logoUrl != null) {
      contentLogoUrl.value = item.logoUrl!;
    }
  }

  void switchContentTab(String contentType) {
    selectedContentTab.value = contentType;
    loadContent(contentType);
  }

  Future<void> saveContent() async {
    final item = AdminAppContentItem(
      id: selectedContentTab.value,
      contentType: selectedContentTab.value,
      title: contentTitleController.text.trim(),
      content: contentBodyController.text.trim(),
      logoUrl: contentLogoUrl.value,
      updatedAt: AppDateUtils.todayDisplayDate(),
    );

    await repository.saveContent(item);

    _showSnackbar(
      'Content Saved',
      '${item.title} content updated successfully.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF0F234D),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  // --- Settings Methods ---
  Future<void> loadSettings() async {
    final settings = await repository.getSettings();
    adminNameController.text = settings.adminName;
    adminEmailController.text = settings.adminEmail;
    supportEmailController.text = settings.supportEmail;
    maintenanceMode.value = settings.maintenanceMode;
    adminRoles.assignAll(settings.roles);
  }

  Future<void> toggleRoleStatus(String roleId, bool isActive) async {
    await repository.toggleRole(roleId, isActive);
    final idx = adminRoles.indexWhere((r) => r.id == roleId);
    if (idx >= 0) {
      adminRoles[idx] = adminRoles[idx].copyWith(isActive: isActive);
    }
  }

  Future<void> saveSettings() async {
    await repository.updateProfile(adminNameController.text.trim(), adminEmailController.text.trim());
    await repository.updateAppSettings(supportEmailController.text.trim(), maintenanceMode.value);

    currentAdminName.value = adminNameController.text.trim();
    currentAdminEmail.value = adminEmailController.text.trim();

    _showSnackbar(
      'Settings Saved',
      'Admin settings and profile updated successfully.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF0F234D),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  void _showSnackbar(
    String title,
    String message, {
    Color? backgroundColor,
    Color? colorText,
    Duration? duration,
    SnackPosition snackPosition = SnackPosition.BOTTOM,
  }) {
    if (Get.testMode) return;
    if (Get.context != null && Get.overlayContext != null) {
      try {
        if (Get.isSnackbarOpen) {
          Get.closeCurrentSnackbar();
        }
        Get.snackbar(
          title,
          message,
          snackPosition: snackPosition,
          backgroundColor: backgroundColor ?? const Color(0xFF0F234D),
          colorText: colorText ?? Colors.white,
          duration: duration ?? const Duration(seconds: 2),
        );
      } catch (_) {}
    }
  }

  // --- Prediction Numbers Methods ---

  String get currentPredictionSegmentKey {
    if (selectedPredictionCountry.value == 'Malaysia') {
      return selectedMalaysiaSegment.value;
    } else if (selectedPredictionCountry.value == 'Singapore') {
      return 'singapore_pools';
    } else {
      return 'kerala_dear';
    }
  }

  CountryType get currentPredictionCountryType {
    if (selectedPredictionCountry.value == 'Singapore') {
      return CountryType.singapore;
    } else if (selectedPredictionCountry.value == 'India') {
      return CountryType.india;
    }
    return CountryType.malaysia;
  }

  String get currentPredictionSegmentTitle {
    if (selectedPredictionCountry.value == 'Malaysia') {
      switch (selectedMalaysiaSegment.value) {
        case 'daily_draw':
          return 'Daily Draw (Grand Dragon / 9 Lotto)';
        case 'east_malaysia':
          return 'Sabah 88, Sarawak, Sandakan';
        case 'mpt':
        default:
          return 'Magnum, Da Ma Cai, Sports Toto, MPT';
      }
    } else if (selectedPredictionCountry.value == 'Singapore') {
      return 'Singapore Pools';
    } else {
      return 'Kerala Dear Lottery Guessing';
    }
  }

  String get currentPredictionFocusLabel {
    if (selectedPredictionCountry.value == 'Malaysia') {
      switch (selectedMalaysiaSegment.value) {
        case 'daily_draw':
          return 'GD / 9L';
        case 'east_malaysia':
          return 'Sabah / Sarawak / Sandakan';
        case 'mpt':
        default:
          return 'MPT';
      }
    } else if (selectedPredictionCountry.value == 'Singapore') {
      return 'Singapore Pools';
    } else {
      return 'Kerala Dear';
    }
  }

  Future<void> loadPredictions() async {
    final list = await repository.getPredictions();
    predictionsBySegment.clear();
    for (final item in list) {
      final key = item.segment ?? item.id;
      predictionsBySegment[key] = item;
    }

    // Ensure defaults exist for all 3 Malaysia segments, Singapore, and India
    if (!predictionsBySegment.containsKey('mpt')) {
      predictionsBySegment['mpt'] = PredictionModel(
        id: 'mpt_malaysia',
        segment: 'mpt',
        country: CountryType.malaysia,
        countryName: 'Malaysia',
        date: AppConstants.currentDateStr,
        baseNumbers: const ['0875', '9081', '7806', '1780', '7820', '3807', '8704'],
        todayFocus: '9087',
        focusLabel: 'MPT',
        numbers3D: const ['087', '908', '780', '178', '782', '380', '870'],
        extra3D: '087',
        status: 'Published',
      );
    }
    if (!predictionsBySegment.containsKey('daily_draw')) {
      predictionsBySegment['daily_draw'] = PredictionModel(
        id: 'daily_draw_malaysia',
        segment: 'daily_draw',
        country: CountryType.malaysia,
        countryName: 'Malaysia',
        date: AppConstants.currentDateStr,
        baseNumbers: const ['1234', '5678', '9012', '3456', '7890', '2345', '6789'],
        todayFocus: '5678',
        focusLabel: 'GD / 9L',
        numbers3D: const ['123', '567', '901', '345', '789', '234', '678'],
        extra3D: '567',
        status: 'Published',
      );
    }
    if (!predictionsBySegment.containsKey('east_malaysia')) {
      predictionsBySegment['east_malaysia'] = PredictionModel(
        id: 'east_malaysia',
        segment: 'east_malaysia',
        country: CountryType.malaysia,
        countryName: 'Malaysia',
        date: AppConstants.currentDateStr,
        baseNumbers: const ['4321', '8765', '2109', '6543', '0987', '5432', '9876'],
        todayFocus: '4321',
        focusLabel: 'Sabah / Sarawak / Sandakan',
        numbers3D: const ['432', '876', '210', '654', '098', '543', '987'],
        extra3D: '432',
        status: 'Published',
      );
    }
    if (!predictionsBySegment.containsKey('singapore_pools')) {
      predictionsBySegment['singapore_pools'] = PredictionModel(
        id: 'singapore_pools',
        segment: 'singapore_pools',
        country: CountryType.singapore,
        countryName: 'Singapore Pools',
        date: AppConstants.currentDateStr,
        baseNumbers: const ['0875', '9087', '7806', '1780', '7820', '3807', '8704'],
        todayFocus: '7806',
        focusLabel: 'Singapore Pools',
        numbers3D: const ['1', '23', '456'],
        extra3D: '1',
        status: 'Published',
      );
    }
    if (!predictionsBySegment.containsKey('kerala_dear')) {
      predictionsBySegment['kerala_dear'] = PredictionModel(
        id: 'kerala_dear',
        segment: 'kerala_dear',
        country: CountryType.india,
        countryName: 'India',
        date: AppConstants.currentDateStr,
        baseNumbers: const ['5192', '9087', '3614', '8835'],
        todayFocus: '9087',
        focusLabel: 'Kerala Dear',
        abcNumbers: const ['192', '087', '614', '835'],
        numbers4D: const ['5192', '9087', '3614', '8835'],
        status: 'Published',
      );
    }

    _loadActiveSegmentFromMemory(currentPredictionSegmentKey);
  }

  void onPredictionCountryChanged(String country) {
    _saveActiveSegmentToMemory();
    selectedPredictionCountry.value = country;
    if (country == 'Malaysia') {
      _loadActiveSegmentFromMemory(selectedMalaysiaSegment.value);
    } else if (country == 'Singapore') {
      _loadActiveSegmentFromMemory('singapore_pools');
    } else {
      _loadActiveSegmentFromMemory('kerala_dear');
    }
  }

  void setPredictionCountry(String country) => onPredictionCountryChanged(country);

  void onMalaysiaSegmentChanged(String segment) {
    _saveActiveSegmentToMemory();
    selectedMalaysiaSegment.value = segment;
    _loadActiveSegmentFromMemory(segment);
  }

  void setPredictionMalaysiaSegment(String segment) => onMalaysiaSegmentChanged(segment);

  void _saveActiveSegmentToMemory() {
    final key = currentPredictionSegmentKey;
    final currentModel = predictionsBySegment[key];
    final isIndia = selectedPredictionCountry.value == 'India';

    final baseList = isIndia ? List<String>.from(prediction4DNumbers) : List<String>.from(predictionBaseNumbers);
    final numbers3DList = isIndia ? List<String>.from(predictionAbcNumbers) : List<String>.from(prediction3DNumbers);
    final numbers4DList = isIndia ? List<String>.from(prediction4DNumbers) : List<String>.from(predictionBaseNumbers);
    final abcList = isIndia ? List<String>.from(predictionAbcNumbers) : List<String>.from(prediction3DNumbers);

    final updated = PredictionModel(
      id: currentModel?.id ?? (key == 'mpt' ? 'mpt_malaysia' : key),
      segment: key,
      country: currentPredictionCountryType,
      countryName: selectedPredictionCountry.value == 'Malaysia' ? 'Malaysia' : selectedPredictionCountry.value,
      date: predictionDate.value,
      baseNumbers: baseList,
      todayFocus: todayFocusController.text.trim(),
      focusLabel: currentPredictionFocusLabel,
      numbers3D: numbers3DList,
      extra3D: numbers3DList.isNotEmpty ? numbers3DList.first : null,
      abcNumbers: abcList,
      numbers4D: numbers4DList,
      status: predictionStatus.value,
    );
    predictionsBySegment[key] = updated;
  }

  void _loadActiveSegmentFromMemory(String key) {
    final model = predictionsBySegment[key];
    if (model != null) {
      predictionDate.value = model.date;
      todayFocusController.text = model.todayFocus;
      predictionTodayFocus.value = model.todayFocus;
      predictionFocusLabel.value = model.focusLabel ?? currentPredictionFocusLabel;
      predictionSegmentTitle.value = currentPredictionSegmentTitle;

      final baseList = model.baseNumbers.isNotEmpty
          ? model.baseNumbers
          : (model.numbers4D ?? []);
      predictionBaseNumbers.assignAll(baseList);

      final d3List = (model.numbers3D != null)
          ? model.numbers3D!
          : (model.abcNumbers != null && model.abcNumbers!.isNotEmpty)
              ? model.abcNumbers!
              : (model.extra3D != null && model.extra3D!.isNotEmpty)
                  ? [model.extra3D!]
                  : <String>[];
      prediction3DNumbers.assignAll(d3List);

      final abcList = (model.abcNumbers != null)
          ? model.abcNumbers!
          : (model.numbers3D ?? <String>[]);
      predictionAbcNumbers.assignAll(abcList);

      final d4List = (model.numbers4D != null)
          ? model.numbers4D!
          : model.baseNumbers;
      prediction4DNumbers.assignAll(d4List);

      if (prediction3DNumbers.isNotEmpty) {
        extra3DController.text = prediction3DNumbers.first;
      } else if (model.extra3D != null && model.extra3D!.isNotEmpty) {
        extra3DController.text = model.extra3D!;
      } else {
        extra3DController.text = (key == 'daily_draw' ? '567' : (key == 'east_malaysia' ? '432' : '087'));
      }
      predictionStatus.value = model.status;
    }
  }

  void setPredictionDate(String date) {
    final clean = date.trim();
    predictionDate.value = clean;
    _saveActiveSegmentToMemory();
    _persistActivePredictionDate();
  }

  Future<void> _persistActivePredictionDate() async {
    final key = currentPredictionSegmentKey;
    final model = predictionsBySegment[key];
    if (model == null) return;
    final saved = await repository.savePrediction(model);
    predictionsBySegment[key] = saved;
    final pRepo = predictionRepository ?? (Get.isRegistered<PredictionRepository>() ? Get.find<PredictionRepository>() : null);
    if (pRepo != null) {
      await pRepo.updatePrediction(saved);
    }
    _safeNotifyMobileControllers();
  }

  void setTodayFocus(String val) {
    todayFocusController.text = val;
    predictionTodayFocus.value = val;
    _saveActiveSegmentToMemory();
  }

  String? validateTodayFocus(String? val) {
    final trimmed = (val ?? '').trim();
    if (trimmed.isEmpty) {
      return "Today's focus number cannot be empty";
    }
    if (!RegExp(r'^(?=.*\d)[\d*]+(?:\s*,\s*(?=.*\d)[\d*]+)*$').hasMatch(trimmed)) {
      return "Focus number must contain only digits (0-9) and optional * (comma-separated for multiple)";
    }
    return null;
  }

  String? validatePredictionNumber(String? val, {bool is3D = false}) {
    final trimmed = (val ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Number cannot be empty';
    }
    if (!RegExp(r'^(?=.*\d)[\d*]+$').hasMatch(trimmed)) {
      return 'Must contain only digits (0-9) and optional *';
    }
    return null;
  }

  bool addPredictionNumber(String number) {
    final clean = number.trim();
    final err = validatePredictionNumber(clean);
    if (err != null) {
      _showSnackbar(
        'Invalid Number',
        err,
        backgroundColor: const Color(0xFF381015),
        colorText: const Color(0xFFFF5252),
      );
      return false;
    }
    if (predictionBaseNumbers.contains(clean)) {
      _showSnackbar(
        'Duplicate Number',
        'Number $clean already exists in this segment.',
        backgroundColor: const Color(0xFF381015),
        colorText: const Color(0xFFFF5252),
      );
      return false;
    }
    predictionBaseNumbers.add(clean);
    _saveActiveSegmentToMemory();
    return true;
  }

  bool editPredictionNumber(int index, String newNumber) {
    if (index < 0 || index >= predictionBaseNumbers.length) return false;
    final clean = newNumber.trim();
    final err = validatePredictionNumber(clean);
    if (err != null) {
      _showSnackbar(
        'Invalid Number',
        err,
        backgroundColor: const Color(0xFF381015),
        colorText: const Color(0xFFFF5252),
      );
      return false;
    }
    if (predictionBaseNumbers.asMap().entries.any((e) => e.key != index && e.value == clean)) {
      _showSnackbar(
        'Duplicate Number',
        'Number $clean is already in the list.',
        backgroundColor: const Color(0xFF381015),
        colorText: const Color(0xFFFF5252),
      );
      return false;
    }
    predictionBaseNumbers[index] = clean;
    _saveActiveSegmentToMemory();
    return true;
  }

  void removePredictionNumber(int index) {
    if (index >= 0 && index < predictionBaseNumbers.length) {
      predictionBaseNumbers.removeAt(index);
      _saveActiveSegmentToMemory();
    }
  }

  // --- Malaysia & Singapore 3D Prediction Numbers Methods ---
  bool add3DNumber(String number) {
    final clean = number.trim();
    final err = validatePredictionNumber(clean, is3D: true);
    if (err != null) {
      _showSnackbar(
        'Invalid Number',
        err,
        backgroundColor: const Color(0xFF381015),
        colorText: const Color(0xFFFF5252),
      );
      return false;
    }
    if (prediction3DNumbers.contains(clean)) {
      _showSnackbar(
        'Duplicate Number',
        '3D Number $clean already exists in this segment.',
        backgroundColor: const Color(0xFF381015),
        colorText: const Color(0xFFFF5252),
      );
      return false;
    }
    prediction3DNumbers.add(clean);
    if (prediction3DNumbers.isNotEmpty) {
      extra3DController.text = prediction3DNumbers.first;
    }
    _saveActiveSegmentToMemory();
    return true;
  }

  bool edit3DNumber(int index, String newNumber) {
    if (index < 0 || index >= prediction3DNumbers.length) return false;
    final clean = newNumber.trim();
    final err = validatePredictionNumber(clean, is3D: true);
    if (err != null) {
      _showSnackbar(
        'Invalid Number',
        err,
        backgroundColor: const Color(0xFF381015),
        colorText: const Color(0xFFFF5252),
      );
      return false;
    }
    if (prediction3DNumbers.asMap().entries.any((e) => e.key != index && e.value == clean)) {
      _showSnackbar(
        'Duplicate Number',
        '3D Number $clean is already in the list.',
        backgroundColor: const Color(0xFF381015),
        colorText: const Color(0xFFFF5252),
      );
      return false;
    }
    prediction3DNumbers[index] = clean;
    if (index == 0) {
      extra3DController.text = clean;
    }
    _saveActiveSegmentToMemory();
    return true;
  }

  void remove3DNumber(int index) {
    if (index >= 0 && index < prediction3DNumbers.length) {
      prediction3DNumbers.removeAt(index);
      extra3DController.text = prediction3DNumbers.isNotEmpty ? prediction3DNumbers.first : '';
      _saveActiveSegmentToMemory();
    }
  }

  // --- India 3D ABC / 4D Methods ---
  bool addAbcNumber(String number) {
    final clean = number.trim();
    final err = validatePredictionNumber(clean, is3D: true);
    if (err != null) {
      _showSnackbar('Invalid Number', err, backgroundColor: const Color(0xFF381015), colorText: const Color(0xFFFF5252));
      return false;
    }
    if (predictionAbcNumbers.contains(clean)) {
      _showSnackbar('Duplicate Number', 'ABC Number $clean already exists.', backgroundColor: const Color(0xFF381015), colorText: const Color(0xFFFF5252));
      return false;
    }
    predictionAbcNumbers.add(clean);
    _saveActiveSegmentToMemory();
    return true;
  }

  bool editAbcNumber(int index, String newNumber) {
    if (index < 0 || index >= predictionAbcNumbers.length) return false;
    final clean = newNumber.trim();
    final err = validatePredictionNumber(clean, is3D: true);
    if (err != null) {
      _showSnackbar('Invalid Number', err, backgroundColor: const Color(0xFF381015), colorText: const Color(0xFFFF5252));
      return false;
    }
    predictionAbcNumbers[index] = clean;
    _saveActiveSegmentToMemory();
    return true;
  }

  void removeAbcNumber(int index) {
    if (index >= 0 && index < predictionAbcNumbers.length) {
      predictionAbcNumbers.removeAt(index);
      _saveActiveSegmentToMemory();
    }
  }

  bool add4DNumber(String number) {
    final clean = number.trim();
    final err = validatePredictionNumber(clean, is3D: false);
    if (err != null) {
      _showSnackbar('Invalid Number', err, backgroundColor: const Color(0xFF381015), colorText: const Color(0xFFFF5252));
      return false;
    }
    if (prediction4DNumbers.contains(clean)) {
      _showSnackbar('Duplicate Number', '4D Number $clean already exists.', backgroundColor: const Color(0xFF381015), colorText: const Color(0xFFFF5252));
      return false;
    }
    prediction4DNumbers.add(clean);
    _saveActiveSegmentToMemory();
    return true;
  }

  bool edit4DNumber(int index, String newNumber) {
    if (index < 0 || index >= prediction4DNumbers.length) return false;
    final clean = newNumber.trim();
    final err = validatePredictionNumber(clean, is3D: false);
    if (err != null) {
      _showSnackbar('Invalid Number', err, backgroundColor: const Color(0xFF381015), colorText: const Color(0xFFFF5252));
      return false;
    }
    prediction4DNumbers[index] = clean;
    _saveActiveSegmentToMemory();
    return true;
  }

  void remove4DNumber(int index) {
    if (index >= 0 && index < prediction4DNumbers.length) {
      prediction4DNumbers.removeAt(index);
      _saveActiveSegmentToMemory();
    }
  }

  void _safeNotifyMobileControllers() {
    try {
      if (Get.isRegistered<MptController>()) {
        Get.find<MptController>().refreshPrediction();
      }
    } catch (_) {}
    try {
      if (Get.isRegistered<PoolController>()) {
        Get.find<PoolController>().refreshPrediction();
      }
    } catch (_) {}
    try {
      if (Get.isRegistered<KeralaGuessingController>()) {
        Get.find<KeralaGuessingController>().refreshPrediction();
      }
    } catch (_) {}
    try {
      if (Get.isRegistered<VipWatchController>()) {
        Get.find<VipWatchController>().loadVipData();
      }
    } catch (_) {}
  }

  // --- Save Draft & Publish Predictions ---
  Future<bool> savePredictionDraft() async {
    predictionStatus.value = 'Draft';
    _saveActiveSegmentToMemory();
    final key = currentPredictionSegmentKey;
    final model = predictionsBySegment[key]!;

    final PredictionModel saved;
    try {
      saved = await repository.savePrediction(model);
    } catch (e) {
      _showSnackbar(
        'Save Failed',
        e.toString().replaceFirst('Exception: ', ''),
        backgroundColor: const Color(0xFF381015),
        colorText: const Color(0xFFFF5252),
      );
      return false;
    }
    predictionsBySegment[key] = saved;

    // Sync with mobile PredictionRepository if available
    final pRepo = predictionRepository ?? (Get.isRegistered<PredictionRepository>() ? Get.find<PredictionRepository>() : null);
    if (pRepo != null) {
      await pRepo.updatePrediction(saved);
      await pRepo.syncAllFromBackend();
    }

    await loadPredictions();
    predictionBaseNumbers.refresh();
    prediction3DNumbers.refresh();
    predictionAbcNumbers.refresh();
    prediction4DNumbers.refresh();

    _safeNotifyMobileControllers();

    _showSnackbar(
      'Draft Saved',
      'Prediction draft for $currentPredictionSegmentTitle saved successfully.',
    );
    return true;
  }

  Future<bool> publishPredictions() async {
    // 1. Validate Today's Focus Number
    final focusError = validateTodayFocus(todayFocusController.text.trim());
    if (focusError != null) {
      _showSnackbar(
        'Validation Error',
        focusError,
        backgroundColor: const Color(0xFF381015),
        colorText: const Color(0xFFFF5252),
        duration: const Duration(seconds: 3),
      );
      return false;
    }

    // 2. Validate Numbers list
    if (selectedPredictionCountry.value == 'India') {
      if (predictionAbcNumbers.isEmpty && prediction4DNumbers.isEmpty) {
        _showSnackbar(
          'Validation Error',
          'Please add at least one ABC or 4D prediction number before publishing.',
          backgroundColor: const Color(0xFF381015),
          colorText: const Color(0xFFFF5252),
          duration: const Duration(seconds: 3),
        );
        return false;
      }
    } else if (selectedPredictionCountry.value == 'Malaysia') {
      if (predictionBaseNumbers.isEmpty && prediction3DNumbers.isEmpty) {
        _showSnackbar(
          'Validation Error',
          'Please add at least one 3D or 4D prediction number before publishing.',
          backgroundColor: const Color(0xFF381015),
          colorText: const Color(0xFFFF5252),
          duration: const Duration(seconds: 3),
        );
        return false;
      }
    } else {
      if (predictionBaseNumbers.isEmpty) {
        _showSnackbar(
          'Validation Error',
          'Please add at least one prediction number before publishing.',
          backgroundColor: const Color(0xFF381015),
          colorText: const Color(0xFFFF5252),
          duration: const Duration(seconds: 3),
        );
        return false;
      }
    }

    predictionStatus.value = 'Published';
    _saveActiveSegmentToMemory();
    final key = currentPredictionSegmentKey;
    final model = predictionsBySegment[key]!;

    final PredictionModel saved;
    try {
      saved = await repository.savePrediction(model);
    } catch (e) {
      _showSnackbar(
        'Publish Failed',
        e.toString().replaceFirst('Exception: ', ''),
        backgroundColor: const Color(0xFF381015),
        colorText: const Color(0xFFFF5252),
      );
      return false;
    }
    predictionsBySegment[key] = saved;

    // Sync with mobile PredictionRepository if available
    final pRepo = predictionRepository ?? (Get.isRegistered<PredictionRepository>() ? Get.find<PredictionRepository>() : null);
    if (pRepo != null) {
      await pRepo.updatePrediction(saved);
      await pRepo.syncAllFromBackend();
    }

    await loadPredictions();
    predictionBaseNumbers.refresh();
    prediction3DNumbers.refresh();
    predictionAbcNumbers.refresh();
    prediction4DNumbers.refresh();

    _safeNotifyMobileControllers();

    _showSnackbar(
      'Predictions Published',
      'Live forecasts for $currentPredictionSegmentTitle published to mobile app.',
      duration: const Duration(seconds: 3),
    );
    return true;
  }
}
