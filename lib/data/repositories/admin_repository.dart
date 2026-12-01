import '../../core/constants/app_constants.dart';
import '../../core/services/admin_api_service.dart';
import '../../core/widgets/country_flag.dart';
import '../models/admin_model.dart';
import '../models/prediction_model.dart';

abstract class IAdminRepository {
  Future<AdminDashboardData> getDashboardData();
  Future<List<AdminUserActivityItem>> getUserActivities({String? search, String? dateFilter});
  void recordUserLogin(AdminUserActivityItem user);
  Future<List<AdminVipItem>> getVipNumbers({String? country});
  Future<AdminVipItem> saveVipNumbers(AdminVipItem item);
  Future<bool> deleteVipNumbers(String id);
  Future<List<AdminResultProofItem>> getResults({String? country});
  Future<AdminResultProofItem> saveResult(AdminResultProofItem item);
  Future<bool> deleteResult(String id);
  Future<List<AdminNotificationItem>> getNotifications();
  Future<AdminNotificationItem> sendNotification({
    required String title,
    required String message,
    required String audience,
    bool isScheduled = false,
    String? scheduledTime,
  });
  Future<AdminAppContentItem> getContent(String contentType);
  Future<AdminAppContentItem> saveContent(AdminAppContentItem item);
  Future<AdminSettingsModel> getSettings();
  Future<bool> updateProfile(String name, String email);
  Future<bool> changePassword(String currentPassword, String newPassword);
  Future<bool> updateAppSettings(String supportEmail, bool maintenanceMode);
  Future<bool> toggleRole(String roleId, bool isActive);
  Future<bool> loginAdmin({required String email, required String password});
  Future<void> logoutAdmin();
  Future<List<PredictionModel>> getPredictions({String? country});
  Future<PredictionModel?> getPredictionBySegment(String segmentKey);
  Future<PredictionModel> savePrediction(PredictionModel item);
}

class AdminRepository implements IAdminRepository {
  final IAdminApiService? apiService;

  AdminRepository({this.apiService});

  // In-memory data store matching screenshot data
  final List<AdminVipItem> _vipItems = [
    const AdminVipItem(
      id: '1',
      country: 'Malaysia',
      countryType: CountryType.malaysia,
      provider: 'Magnum / Sports Toto / MPT',
      segment: 'mpt',
      date: '24 Nov 2026',
      numbers: ['0875', '9087', '7806'],
      status: 'Published',
      type: 'Focus',
      todayFocus: '9087',
    ),
    const AdminVipItem(
      id: '2',
      country: 'Singapore',
      countryType: CountryType.singapore,
      provider: 'Singapore 4D',
      segment: 'singapore_pools',
      date: '24 Nov 2026',
      numbers: ['5192', '3614', '8835'],
      status: 'Published',
      type: 'Focus',
      todayFocus: '7806',
    ),
    const AdminVipItem(
      id: '3',
      country: 'India',
      countryType: CountryType.india,
      provider: 'Dear and Kerala',
      segment: 'kerala_dear',
      date: '24 Nov 2026',
      numbers: ['140', '3140'],
      status: 'Published',
      type: 'VIP',
      todayFocus: '3140',
      allBoard: '0',
      abc: '140',
      abAcBc: '10, 14, 40',
      d4: '3140',
    ),
  ];

  final List<AdminResultProofItem> _resultItems = [
    const AdminResultProofItem(
      id: '1',
      country: 'Malaysia',
      countryType: CountryType.malaysia,
      provider: 'Magnum / Sports Toto / MPT',
      segment: 'mpt',
      type: '4D',
      drawDate: '24 Nov 2026',
      firstPrize: '9087',
      secondPrize: '7806',
      thirdPrize: '0875',
      caption: 'Magnum 4D Official Results - 24 Nov 2026',
      proofUrl: 'assets/images/proof_magnum_24nov.png',
      documentName: 'Magnum 4D Official Results - 24 Nov 2026.pdf',
      status: 'Published',
    ),
    const AdminResultProofItem(
      id: '2',
      country: 'Singapore',
      countryType: CountryType.singapore,
      provider: 'Singapore 4D',
      segment: 'singapore_pools',
      type: '4D',
      drawDate: '23 Nov 2026',
      firstPrize: '5192',
      secondPrize: '3614',
      thirdPrize: '8835',
      caption: 'Singapore 4D Official Results - 23 Nov 2026',
      proofUrl: 'assets/images/proof_sg_23nov.png',
      documentName: 'Singapore 4D Official Results - 23 Nov 2026.pdf',
      status: 'Published',
    ),
    const AdminResultProofItem(
      id: '3',
      country: 'India',
      countryType: CountryType.india,
      provider: 'India (Kerala)',
      segment: 'kerala_dear',
      type: '4D',
      drawDate: '23 Nov 2026',
      firstPrize: '7625',
      secondPrize: '9876',
      thirdPrize: '4567',
      caption: 'Kerala Lottery Official Results - 23 Nov 2026',
      proofUrl: 'assets/images/proof_kerala_23nov.png',
      documentName: 'Kerala Lottery Official Results - 23 Nov 2026.pdf',
      status: 'Draft',
    ),
  ];

  final List<AdminNotificationItem> _notificationItems = [
    const AdminNotificationItem(
      id: '1',
      title: "Today's 4D Prediction",
      message: "Today's focus number is 9087. Check the prediction list now!",
      audience: 'All Countries',
      scheduledAt: '—',
      sentAt: '24 Nov 2026, 10:30 AM',
      status: 'Sent',
    ),
    const AdminNotificationItem(
      id: '2',
      title: 'New VIP Numbers Available',
      message: 'Exclusive VIP numbers updated for Malaysia Magnum & Sports Toto.',
      audience: 'Malaysia',
      scheduledAt: '—',
      sentAt: '23 Nov 2026, 09:00 AM',
      status: 'Sent',
    ),
    const AdminNotificationItem(
      id: '3',
      title: 'Draw Result Update',
      message: 'Official Singapore 4D winning results published with certified proof.',
      audience: 'Singapore',
      scheduledAt: '—',
      sentAt: '23 Nov 2026, 08:45 AM',
      status: 'Sent',
    ),
  ];

  final Map<String, AdminAppContentItem> _appContents = {
    'about_us': const AdminAppContentItem(
      id: '1',
      contentType: 'about_us',
      title: 'About Us',
      content:
          'VBR is a prediction and results information platform providing 3D and 4D prediction numbers, VIP numbers and official draw results with proof. Our goal is to deliver accurate, timely and easy-to-access information for our users.',
      logoUrl: 'assets/images/vbr_logo.png',
      updatedAt: '24 Nov 2026',
    ),
    'welcome': const AdminAppContentItem(
      id: '2',
      contentType: 'welcome',
      title: 'Welcome to VBR',
      content:
          'Welcome to VBR – 3D & 4D Prediction Analyst! Your trusted daily forecast companion for Malaysia, Singapore, and India lottery draws.',
      logoUrl: 'assets/images/vbr_logo.png',
      updatedAt: '24 Nov 2026',
    ),
    'terms': const AdminAppContentItem(
      id: '3',
      contentType: 'terms',
      title: 'Terms and Conditions',
      content:
          'Please read these terms and conditions carefully before using VBR. All prediction numbers are provided for informational and analytical purposes only.',
      logoUrl: 'assets/images/vbr_logo.png',
      updatedAt: '24 Nov 2026',
    ),
    'privacy': const AdminAppContentItem(
      id: '4',
      contentType: 'privacy',
      title: 'Privacy Policy',
      content:
          'We value your privacy. VBR does not sell or distribute personal information to third parties. Data is used strictly for personalized experience.',
      logoUrl: 'assets/images/vbr_logo.png',
      updatedAt: '24 Nov 2026',
    ),
  };

  AdminSettingsModel _settings = const AdminSettingsModel(
    adminName: 'Admin',
    adminEmail: 'admin@vbr.com',
    supportEmail: 'support@vbr.com',
    maintenanceMode: false,
    roles: [
      AdminRoleItem(
        id: '1',
        roleName: 'Super Admin',
        description: 'Full access to all features',
        isActive: true,
      ),
      AdminRoleItem(
        id: '2',
        roleName: 'Content Admin',
        description: 'Manage predictions, VIP, results & app content',
        isActive: true,
      ),
      AdminRoleItem(
        id: '3',
        roleName: 'Notification Admin',
        description: 'Send notifications to app users',
        isActive: true,
      ),
      AdminRoleItem(
        id: '4',
        roleName: 'Viewer',
        description: 'View only (no add / edit / publish)',
        isActive: false,
      ),
    ],
  );

  final List<AdminUserActivityItem> _userActivityItems = [];

  @override
  void recordUserLogin(AdminUserActivityItem user) {
    final cleanPhone = user.mobileNumber.replaceAll(RegExp(r'[\s\-\+\(\)]'), '');
    final idx = _userActivityItems.indexWhere((u) =>
        (u.userId.isNotEmpty && u.userId == user.userId) ||
        (u.email.isNotEmpty && u.email.toLowerCase() == user.email.toLowerCase()) ||
        (cleanPhone.isNotEmpty &&
            cleanPhone.length >= 7 &&
            u.mobileNumber.replaceAll(RegExp(r'[\s\-\+\(\)]'), '').endsWith(cleanPhone.length > 7 ? cleanPhone.substring(cleanPhone.length - 7) : cleanPhone)));
    if (idx >= 0) {
      final existing = _userActivityItems[idx];
      _userActivityItems[idx] = AdminUserActivityItem(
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
      _userActivityItems.insert(0, user);
    }
    _userActivityItems.sort((a, b) => b.lastLoginTimestamp.compareTo(a.lastLoginTimestamp));
  }

  @override
  Future<List<AdminUserActivityItem>> getUserActivities({String? search, String? dateFilter}) async {
    List<AdminUserActivityItem> list = List.from(_userActivityItems);
    if (search != null && search.trim().isNotEmpty) {
      final q = search.trim().toLowerCase();
      list = list.where((u) {
        return u.userId.toLowerCase().contains(q) ||
            u.userName.toLowerCase().contains(q) ||
            u.email.toLowerCase().contains(q) ||
            u.mobileNumber.toLowerCase().contains(q) ||
            u.accountStatus.toLowerCase().contains(q);
      }).toList();
    }
    list.sort((a, b) => b.lastLoginTimestamp.compareTo(a.lastLoginTimestamp));
    return list;
  }

  @override
  Future<AdminDashboardData> getDashboardData() async {
    // If remote service is available, try it
    if (apiService != null) {
      try {
        final res = await apiService!.getDashboard();
        if (res.isOk && res.body != null) {
          final body = res.body is Map<String, dynamic>
              ? res.body as Map<String, dynamic>
              : Map<String, dynamic>.from(res.body as Map);
          final data = AdminDashboardData.fromJson(body);
          _userActivityItems.clear();
          _userActivityItems.addAll(data.userActivities);
          return data;
        }
      } catch (_) {}
    }

    final sortedUsers = List<AdminUserActivityItem>.from(_userActivityItems)
      ..sort((a, b) => b.lastLoginTimestamp.compareTo(a.lastLoginTimestamp));

    final now = DateTime.now();
    bool isToday(DateTime d) => d.year == now.year && d.month == now.month && d.day == now.day;
    final totalUsers = sortedUsers.length;
    final todayLogins = sortedUsers.where((u) => isToday(u.lastLoginTimestamp)).length;
    final activeUsers = sortedUsers.where((u) => u.accountStatus.toLowerCase() == 'active').length;
    final newToday = sortedUsers.where((u) => isToday(u.lastLoginTimestamp)).length;

    return AdminDashboardData(
      totalRegisteredUsers: totalUsers,
      todayLoggedInUsers: todayLogins,
      newRegistrationsToday: newToday,
      recentActiveUsers: activeUsers,
      userActivities: sortedUsers,
      totalCountries: 3,
      publishedPredictions: 0,
      vipUpdates: 0,
      resultsAdded: 0,
      mobileAppConnected: true,
      recentActivities: const [],
      countrySummaries: const [],
    );
  }

  @override
  Future<List<AdminVipItem>> getVipNumbers({String? country}) async {
    if (apiService != null) {
      try {
        final res = await apiService!.getVipNumbers(country: country);
        if (res.isOk && res.body is List) {
          final list = (res.body as List)
              .map((e) => AdminVipItem.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();
          _vipItems.clear();
          _vipItems.addAll(list);
          if (country == null || country.isEmpty) {
            return list;
          }
          return list
              .where((e) => e.country.toLowerCase() == country.toLowerCase())
              .toList();
        }
      } catch (_) {}
    }
    if (country == null || country.isEmpty) {
      return List.unmodifiable(_vipItems);
    }
    return _vipItems
        .where((e) => e.country.toLowerCase() == country.toLowerCase())
        .toList();
  }

  @override
  Future<AdminVipItem> saveVipNumbers(AdminVipItem item) async {
    if (apiService != null) {
      try {
        final res = await apiService!.saveVipNumbers(item.toJson());
        if (res.isOk && res.body is Map) {
          final saved = AdminVipItem.fromJson(Map<String, dynamic>.from(res.body as Map));
          final idx = _vipItems.indexWhere((e) => e.id == saved.id);
          if (idx >= 0) {
            _vipItems[idx] = saved;
          } else {
            _vipItems.insert(0, saved);
          }
          return saved;
        }
      } catch (_) {}
    }
    final idx = _vipItems.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      _vipItems[idx] = item;
    } else {
      _vipItems.insert(0, item);
    }
    return item;
  }

  @override
  Future<bool> deleteVipNumbers(String id) async {
    if (apiService != null) {
      try {
        await apiService!.deleteVipNumbers(id);
      } catch (_) {}
    }
    _vipItems.removeWhere((e) => e.id == id);
    return true;
  }

  @override
  Future<List<AdminResultProofItem>> getResults({String? country}) async {
    if (apiService != null) {
      try {
        final res = await apiService!.getResults(country: country);
        if (res.isOk && res.body is List) {
          final items = (res.body as List)
              .map((e) => AdminResultProofItem.fromJson(e as Map<String, dynamic>))
              .toList();
          if (items.isNotEmpty) {
            _resultItems.clear();
            _resultItems.addAll(items);
            return items;
          }
        }
      } catch (_) {}
    }
    if (country == null || country.isEmpty) {
      return List.unmodifiable(_resultItems);
    }
    return _resultItems
        .where((e) => e.country.toLowerCase() == country.toLowerCase())
        .toList();
  }

  @override
  Future<AdminResultProofItem> saveResult(AdminResultProofItem item) async {
    if (apiService != null) {
      try {
        final res = await apiService!.saveResult(item.toJson());
        if (res.isOk && res.body is Map) {
          final saved = AdminResultProofItem.fromJson(res.body as Map<String, dynamic>);
          final idx = _resultItems.indexWhere((e) => e.id == saved.id);
          if (idx >= 0) {
            _resultItems[idx] = saved;
          } else {
            _resultItems.insert(0, saved);
          }
          return saved;
        }
      } catch (_) {}
    }
    final idx = _resultItems.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      _resultItems[idx] = item;
    } else {
      final newItem = item.copyWith(id: (_resultItems.length + 1).toString());
      _resultItems.insert(0, newItem);
      return newItem;
    }
    return item;
  }

  @override
  Future<bool> deleteResult(String id) async {
    if (apiService != null) {
      try {
        await apiService!.deleteResult(id);
      } catch (_) {}
    }
    _resultItems.removeWhere((e) => e.id == id);
    return true;
  }

  @override
  Future<List<AdminNotificationItem>> getNotifications() async {
    if (apiService != null) {
      try {
        final res = await apiService!.getNotifications();
        if (res.isOk && res.body is List) {
          final items = (res.body as List)
              .map((e) => AdminNotificationItem.fromJson(e as Map<String, dynamic>))
              .toList();
          if (items.isNotEmpty) {
            _notificationItems.clear();
            _notificationItems.addAll(items);
            return items;
          }
        }
      } catch (_) {}
    }
    return List.unmodifiable(_notificationItems);
  }

  @override
  Future<AdminNotificationItem> sendNotification({
    required String title,
    required String message,
    required String audience,
    bool isScheduled = false,
    String? scheduledTime,
  }) async {
    final payload = <String, dynamic>{
      'title': title,
      'message': message,
      'audience': audience,
      'isScheduled': isScheduled,
    };
    if (scheduledTime != null) {
      payload['scheduledTime'] = scheduledTime;
    }
    if (apiService != null) {
      try {
        final res = await apiService!.sendNotification(payload);
        if (res.isOk && res.body is Map) {
          final item = AdminNotificationItem.fromJson(res.body as Map<String, dynamic>);
          _notificationItems.insert(0, item);
          return item;
        }
      } catch (_) {}
    }
    final newItem = AdminNotificationItem(
      id: (_notificationItems.length + 1).toString(),
      title: title,
      message: message,
      audience: audience,
      scheduledAt: isScheduled ? (scheduledTime ?? '24 Nov 2026, 10:30 AM') : '—',
      sentAt: isScheduled ? '—' : '24 Nov 2026, 10:30 AM',
      status: isScheduled ? 'Scheduled' : 'Sent',
    );
    _notificationItems.insert(0, newItem);
    return newItem;
  }

  @override
  Future<AdminAppContentItem> getContent(String contentType) async {
    if (apiService != null) {
      try {
        final res = await apiService!.getContent(contentType);
        if (res.isOk && res.body is Map) {
          final item = AdminAppContentItem.fromJson(res.body as Map<String, dynamic>);
          _appContents[contentType] = item;
          return item;
        }
      } catch (_) {}
    }
    final titleStr = contentType.isNotEmpty
        ? '${contentType[0].toUpperCase()}${contentType.substring(1)}'
        : contentType;

    return _appContents[contentType] ??
        AdminAppContentItem(
          id: 'custom',
          contentType: contentType,
          title: titleStr,
          content: '',
          updatedAt: '24 Nov 2026',
        );
  }

  @override
  Future<AdminAppContentItem> saveContent(AdminAppContentItem item) async {
    if (apiService != null) {
      try {
        final res = await apiService!.saveContent(item.toJson());
        if (res.isOk && res.body is Map) {
          final saved = AdminAppContentItem.fromJson(res.body as Map<String, dynamic>);
          _appContents[item.contentType] = saved;
          return saved;
        }
      } catch (_) {}
    }
    _appContents[item.contentType] = item;
    return item;
  }

  @override
  Future<AdminSettingsModel> getSettings() async {
    if (apiService != null) {
      try {
        final res = await apiService!.getSettings();
        if (res.isOk && res.body is Map) {
          final s = AdminSettingsModel.fromJson(res.body as Map<String, dynamic>);
          _settings = s;
          return s;
        }
      } catch (_) {}
    }
    return _settings;
  }

  @override
  Future<bool> updateProfile(String name, String email) async {
    if (apiService != null) {
      try {
        await apiService!.updateProfile({'name': name, 'email': email});
      } catch (_) {}
    }
    _settings = _settings.copyWith(adminName: name, adminEmail: email);
    return true;
  }

  @override
  Future<bool> changePassword(String currentPassword, String newPassword) async {
    if (apiService != null) {
      try {
        await apiService!.changePassword({'currentPassword': currentPassword, 'newPassword': newPassword});
      } catch (_) {}
    }
    return true;
  }

  @override
  Future<bool> updateAppSettings(String supportEmail, bool maintenanceMode) async {
    if (apiService != null) {
      try {
        await apiService!.updateAppSettings({'supportEmail': supportEmail, 'maintenanceMode': maintenanceMode});
      } catch (_) {}
    }
    _settings = _settings.copyWith(
      supportEmail: supportEmail,
      maintenanceMode: maintenanceMode,
    );
    return true;
  }

  @override
  Future<bool> toggleRole(String roleId, bool isActive) async {
    if (apiService != null) {
      try {
        await apiService!.toggleRole(roleId, isActive);
      } catch (_) {}
    }
    final updatedRoles = _settings.roles.map((role) {
      if (role.id == roleId) {
        return role.copyWith(isActive: isActive);
      }
      return role;
    }).toList();
    _settings = _settings.copyWith(roles: updatedRoles);
    return true;
  }

  @override
  Future<bool> loginAdmin({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return false;
    }
    if (password.length < 5) {
      return false;
    }
    return true;
  }

  final Map<String, PredictionModel> _predictionItems = {
    'mpt': const PredictionModel(
      id: 'mpt_malaysia',
      segment: 'mpt',
      country: CountryType.malaysia,
      countryName: 'Malaysia',
      date: AppConstants.currentDateStr,
      baseNumbers: ['0875', '9081', '7806', '1780', '7820', '3807', '8704'],
      numbers3D: ['087', '908', '780', '178', '782', '380', '870'],
      extra3D: '087',
      todayFocus: '9087',
      focusLabel: 'MPT',
      status: 'Published',
    ),
    'daily_draw': const PredictionModel(
      id: 'daily_draw_malaysia',
      segment: 'daily_draw',
      country: CountryType.malaysia,
      countryName: 'Malaysia',
      date: AppConstants.currentDateStr,
      baseNumbers: ['1234', '5678', '9012', '3456', '7890', '2345', '6789'],
      numbers3D: ['123', '567', '901', '345', '789', '234', '678'],
      extra3D: '567',
      todayFocus: '5678',
      focusLabel: 'GD / 9L',
      status: 'Published',
    ),
    'east_malaysia': const PredictionModel(
      id: 'east_malaysia',
      segment: 'east_malaysia',
      country: CountryType.malaysia,
      countryName: 'Malaysia',
      date: AppConstants.currentDateStr,
      baseNumbers: ['4321', '8765', '2109', '6543', '0987', '5432', '9876'],
      numbers3D: ['432', '876', '210', '654', '098', '543', '987'],
      extra3D: '432',
      todayFocus: '4321',
      focusLabel: 'Sabah / Sarawak / Sandakan',
      status: 'Published',
    ),
    'singapore_pools': const PredictionModel(
      id: 'singapore_pools',
      segment: 'singapore_pools',
      country: CountryType.singapore,
      countryName: 'Singapore Pools',
      date: AppConstants.currentDateStr,
      baseNumbers: ['0875', '9087', '7806', '1780', '7820', '3807', '8704'],
      numbers3D: ['1', '23', '456'],
      todayFocus: '7806',
      focusLabel: 'Singapore Pools',
      extra3D: '1',
      status: 'Published',
    ),
    'kerala_dear': const PredictionModel(
      id: 'kerala_dear',
      segment: 'kerala_dear',
      country: CountryType.india,
      countryName: 'India',
      date: AppConstants.currentDateStr,
      baseNumbers: ['5192', '9087', '3614', '8835'],
      todayFocus: '9087',
      focusLabel: 'Kerala Dear',
      abcNumbers: ['192', '087', '614', '835'],
      numbers4D: ['5192', '9087', '3614', '8835'],
      status: 'Published',
    ),
  };

  @override
  Future<void> logoutAdmin() async {
    await Future.delayed(const Duration(milliseconds: 100));
  }

  @override
  Future<List<PredictionModel>> getPredictions({String? country}) async {
    if (apiService != null) {
      try {
        final res = await apiService!.getPredictions(country: country);
        if (res.isOk && res.body is List) {
          final list = (res.body as List)
              .map((e) => PredictionModel.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();
          for (final item in list) {
            final key = item.segment ?? item.id;
            _predictionItems[key] = item;
          }
          if (country != null) {
            final cLower = country.toLowerCase();
            return list
                .where((p) =>
                    p.countryName.toLowerCase().contains(cLower) ||
                    p.country.name.contains(cLower))
                .toList();
          }
          return list;
        }
      } catch (_) {}
    }
    if (country != null) {
      final cLower = country.toLowerCase();
      return _predictionItems.values
          .where((p) =>
              p.countryName.toLowerCase().contains(cLower) ||
              p.country.name.contains(cLower))
          .toList();
    }
    return _predictionItems.values.toList();
  }

  @override
  Future<PredictionModel?> getPredictionBySegment(String segmentKey) async {
    return _predictionItems[segmentKey];
  }

  @override
  Future<PredictionModel> savePrediction(PredictionModel item) async {
    if (apiService != null) {
      try {
        final res = await apiService!.savePredictions(item.toJson());
        if (res.isOk && res.body is Map) {
          final saved = PredictionModel.fromJson(Map<String, dynamic>.from(res.body as Map));
          final key = saved.segment ?? saved.id;
          _predictionItems[key] = saved;
          return saved;
        }
      } catch (_) {}
    }
    final key = item.segment ?? item.id;
    _predictionItems[key] = item;
    return item;
  }
}
