import '../../core/utils/app_date_utils.dart';
import '../../core/widgets/country_flag.dart';

class AdminUserActivityItem {
  final String userId;
  final String userName;
  final String email;
  final String mobileNumber;
  final String registrationDate;
  final String lastLoginDateTime;
  final DateTime lastLoginTimestamp;
  final String accountStatus;

  const AdminUserActivityItem({
    required this.userId,
    required this.userName,
    required this.email,
    required this.mobileNumber,
    required this.registrationDate,
    required this.lastLoginDateTime,
    required this.lastLoginTimestamp,
    this.accountStatus = 'Active',
  });

  factory AdminUserActivityItem.fromJson(Map<String, dynamic> json) {
    return AdminUserActivityItem(
      userId: json['user_id'] as String? ?? json['userId'] as String? ?? '',
      userName: json['user_name'] as String? ?? json['userName'] as String? ?? json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      mobileNumber: json['mobile_number'] as String? ?? json['mobileNumber'] as String? ?? json['phone'] as String? ?? '',
      registrationDate: json['registration_date'] as String? ?? json['registrationDate'] as String? ?? '',
      lastLoginDateTime: json['last_login_date_time'] as String? ?? json['lastLoginDateTime'] as String? ?? '',
      lastLoginTimestamp: json['last_login_timestamp'] != null
          ? DateTime.tryParse(json['last_login_timestamp'] as String) ?? DateTime.now()
          : (json['lastLoginTimestamp'] != null
              ? DateTime.tryParse(json['lastLoginTimestamp'] as String) ?? DateTime.now()
              : DateTime.now()),
      accountStatus: json['account_status'] as String? ?? json['accountStatus'] as String? ?? json['status'] as String? ?? 'Active',
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'userId': userId,
        'user_name': userName,
        'userName': userName,
        'email': email,
        'mobile_number': mobileNumber,
        'mobileNumber': mobileNumber,
        'registration_date': registrationDate,
        'registrationDate': registrationDate,
        'last_login_date_time': lastLoginDateTime,
        'lastLoginDateTime': lastLoginDateTime,
        'last_login_timestamp': lastLoginTimestamp.toIso8601String(),
        'lastLoginTimestamp': lastLoginTimestamp.toIso8601String(),
        'account_status': accountStatus,
        'accountStatus': accountStatus,
      };
}

class AdminDashboardData {
  // Simplified user-centric dashboard metrics
  final int totalRegisteredUsers;
  final int todayLoggedInUsers;
  final int newRegistrationsToday;
  final int recentActiveUsers;
  final List<AdminUserActivityItem> userActivities;

  // Legacy/compatibility fields
  final int totalCountries;
  final int publishedPredictions;
  final int vipUpdates;
  final int resultsAdded;
  final List<AdminActivityItem> recentActivities;
  final List<AdminCountrySummary> countrySummaries;
  final bool mobileAppConnected;

  const AdminDashboardData({
    this.totalRegisteredUsers = 0,
    this.todayLoggedInUsers = 0,
    this.newRegistrationsToday = 0,
    this.recentActiveUsers = 0,
    this.userActivities = const [],
    this.totalCountries = 3,
    this.publishedPredictions = 0,
    this.vipUpdates = 0,
    this.resultsAdded = 0,
    this.recentActivities = const [],
    this.countrySummaries = const [],
    this.mobileAppConnected = true,
  });

  factory AdminDashboardData.fromJson(Map<String, dynamic> json) {
    return AdminDashboardData(
      totalRegisteredUsers: json['total_registered_users'] as int? ?? json['totalRegisteredUsers'] as int? ?? 0,
      todayLoggedInUsers: json['today_logged_in_users'] as int? ?? json['todayLoggedInUsers'] as int? ?? 0,
      newRegistrationsToday: json['new_registrations_today'] as int? ?? json['newRegistrationsToday'] as int? ?? 0,
      recentActiveUsers: json['recent_active_users'] as int? ?? json['recentActiveUsers'] as int? ?? 0,
      userActivities: (json['user_activities'] as List<dynamic>? ?? json['userActivities'] as List<dynamic>? ?? [])
          .map((e) => AdminUserActivityItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalCountries: json['total_countries'] as int? ?? json['totalCountries'] as int? ?? 3,
      publishedPredictions: json['published_predictions'] as int? ?? json['publishedPredictions'] as int? ?? 0,
      vipUpdates: json['vip_updates'] as int? ?? json['vipUpdates'] as int? ?? 0,
      resultsAdded: json['results_added'] as int? ?? json['resultsAdded'] as int? ?? 0,
      recentActivities: (json['recent_activities'] as List<dynamic>? ?? json['recentActivities'] as List<dynamic>? ?? [])
          .map((e) => AdminActivityItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      countrySummaries: (json['country_summaries'] as List<dynamic>? ?? json['countrySummaries'] as List<dynamic>? ?? [])
          .map((e) => AdminCountrySummary.fromJson(e as Map<String, dynamic>))
          .toList(),
      mobileAppConnected: json['mobile_app_connected'] as bool? ?? json['mobileAppConnected'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'total_registered_users': totalRegisteredUsers,
        'today_logged_in_users': todayLoggedInUsers,
        'new_registrations_today': newRegistrationsToday,
        'recent_active_users': recentActiveUsers,
        'user_activities': userActivities.map((e) => e.toJson()).toList(),
        'total_countries': totalCountries,
        'published_predictions': publishedPredictions,
        'vip_updates': vipUpdates,
        'results_added': resultsAdded,
        'recent_activities': recentActivities.map((e) => e.toJson()).toList(),
        'country_summaries': countrySummaries.map((e) => e.toJson()).toList(),
        'mobile_app_connected': mobileAppConnected,
      };
}

class AdminActivityItem {
  final String id;
  final String time;
  final String activity;
  final String country;
  final CountryType? countryType;
  final String by;

  const AdminActivityItem({
    required this.id,
    required this.time,
    required this.activity,
    required this.country,
    this.countryType,
    required this.by,
  });

  factory AdminActivityItem.fromJson(Map<String, dynamic> json) {
    CountryType? type;
    final c = (json['country'] as String? ?? '').toLowerCase();
    if (c.contains('malaysia')) {
      type = CountryType.malaysia;
    } else if (c.contains('singapore')) {
      type = CountryType.singapore;
    } else if (c.contains('india')) {
      type = CountryType.india;
    }

    return AdminActivityItem(
      id: json['id'] as String? ?? '',
      time: json['time'] as String? ?? '',
      activity: json['activity'] as String? ?? '',
      country: json['country'] as String? ?? '',
      countryType: type,
      by: json['by'] as String? ?? 'Admin',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'time': time,
        'activity': activity,
        'country': country,
        'by': by,
      };
}

class AdminCountrySummary {
  final String country;
  final CountryType countryType;
  final int predictionsCount;
  final int vipCount;
  final int resultsCount;

  const AdminCountrySummary({
    required this.country,
    required this.countryType,
    required this.predictionsCount,
    required this.vipCount,
    required this.resultsCount,
  });

  factory AdminCountrySummary.fromJson(Map<String, dynamic> json) {
    CountryType type = CountryType.malaysia;
    final c = (json['country'] as String? ?? '').toLowerCase();
    if (c.contains('singapore')) {
      type = CountryType.singapore;
    } else if (c.contains('india')) {
      type = CountryType.india;
    }

    return AdminCountrySummary(
      country: json['country'] as String? ?? 'Malaysia',
      countryType: type,
      predictionsCount: json['predictions_count'] as int? ?? 0,
      vipCount: json['vip_count'] as int? ?? 0,
      resultsCount: json['results_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'country': country,
        'predictions_count': predictionsCount,
        'vip_count': vipCount,
        'results_count': resultsCount,
      };
}

class AdminVipItem {
  final String id;
  final String country;
  final CountryType countryType;
  final String provider;
  final String? segment;
  final String date;
  final List<String> numbers;
  final List<String> numbers3D;
  final String status; // 'Published' or 'Draft'
  final String type; // '3D' or '4D' or 'Focus' or 'VIP'
  final String? todayFocus;
  final String? allBoard;
  final String? abc;
  final String? abAcBc;
  final String? d4;

  const AdminVipItem({
    required this.id,
    required this.country,
    required this.countryType,
    required this.provider,
    this.segment,
    required this.date,
    required this.numbers,
    this.numbers3D = const [],
    required this.status,
    this.type = '4D',
    this.todayFocus,
    this.allBoard,
    this.abc,
    this.abAcBc,
    this.d4,
  });

  String get focusDisplay {
    if (country.toLowerCase().contains('india') || allBoard != null || abc != null) {
      final parts = <String>[];
      if (allBoard != null && allBoard!.isNotEmpty) parts.add('All: $allBoard');
      if (abc != null && abc!.isNotEmpty) parts.add('ABC: $abc');
      if (abAcBc != null && abAcBc!.isNotEmpty) parts.add('Pairs: $abAcBc');
      if (d4 != null && d4!.isNotEmpty) parts.add('4D: $d4');
      if (parts.isNotEmpty) return parts.join(' | ');
    }
    return todayFocus ?? (numbers.isNotEmpty ? numbers.first : '9087');
  }

  AdminVipItem copyWith({
    String? id,
    String? country,
    CountryType? countryType,
    String? provider,
    String? segment,
    String? date,
    List<String>? numbers,
    List<String>? numbers3D,
    String? status,
    String? type,
    String? todayFocus,
    String? allBoard,
    String? abc,
    String? abAcBc,
    String? d4,
  }) {
    return AdminVipItem(
      id: id ?? this.id,
      country: country ?? this.country,
      countryType: countryType ?? this.countryType,
      provider: provider ?? this.provider,
      segment: segment ?? this.segment,
      date: date ?? this.date,
      numbers: numbers ?? this.numbers,
      numbers3D: numbers3D ?? this.numbers3D,
      status: status ?? this.status,
      type: type ?? this.type,
      todayFocus: todayFocus ?? this.todayFocus,
      allBoard: allBoard ?? this.allBoard,
      abc: abc ?? this.abc,
      abAcBc: abAcBc ?? this.abAcBc,
      d4: d4 ?? this.d4,
    );
  }

  factory AdminVipItem.fromJson(Map<String, dynamic> json) {
    CountryType type = CountryType.malaysia;
    final c = (json['countryType'] ?? json['country'] ?? '').toString().toLowerCase();
    if (c.contains('singapore')) {
      type = CountryType.singapore;
    } else if (c.contains('india')) {
      type = CountryType.india;
    }

    return AdminVipItem(
      id: json['id']?.toString() ?? '',
      country: json['country']?.toString() ?? 'Malaysia',
      countryType: type,
      provider: json['provider']?.toString() ?? 'Magnum / Sports Toto / MPT',
      segment: json['segment']?.toString(),
      date: (json['date'] ?? json['draw_date'] ?? json['drawDate'])?.toString() ?? '',
      numbers: (json['numbers'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      numbers3D: (json['numbers3D'] as List<dynamic>? ?? json['numbers_3d'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      status: json['status']?.toString() ?? 'Published',
      type: json['type']?.toString() ?? '4D',
      todayFocus: (json['todayFocus'] ?? json['today_focus'])?.toString(),
      allBoard: (json['allBoard'] ?? json['all_board'])?.toString(),
      abc: json['abc']?.toString(),
      abAcBc: (json['abAcBc'] ?? json['ab_ac_bc'])?.toString(),
      d4: json['d4']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'country': country,
        'countryType': countryType.name,
        'provider': provider,
        'segment': segment,
        'date': date,
        'numbers': numbers,
        'numbers3D': numbers3D,
        'status': status,
        'type': type,
        'todayFocus': todayFocus,
        'allBoard': allBoard,
        'abc': abc,
        'abAcBc': abAcBc,
        'd4': d4,
      };
}

class AdminResultProofItem {
  final String id;
  final String country;
  final CountryType countryType;
  final String provider;
  final String? segment;
  final String drawDate;
  final String firstPrize;
  final String secondPrize;
  final String thirdPrize;
  final String? proofUrl;
  final List<String> proofUrls;
  final String? documentName;
  final List<String> documentNames;
  final String caption;
  final String status; // 'Published' or 'Draft'
  final String type; // '4D' or '3D'

  const AdminResultProofItem({
    required this.id,
    required this.country,
    required this.countryType,
    required this.provider,
    this.segment,
    required this.drawDate,
    required this.firstPrize,
    required this.secondPrize,
    required this.thirdPrize,
    this.proofUrl,
    this.proofUrls = const [],
    this.documentName,
    this.documentNames = const [],
    required this.caption,
    required this.status,
    this.type = '4D',
  });

  List<String> get effectiveProofUrls {
    if (proofUrls.isNotEmpty) {
      return proofUrls.where((e) => e.trim().isNotEmpty).toList();
    }
    if (proofUrl != null && proofUrl!.trim().isNotEmpty) {
      return [proofUrl!.trim()];
    }
    return const [];
  }

  AdminResultProofItem copyWith({
    String? id,
    String? country,
    CountryType? countryType,
    String? provider,
    String? segment,
    String? drawDate,
    String? firstPrize,
    String? secondPrize,
    String? thirdPrize,
    String? proofUrl,
    List<String>? proofUrls,
    String? documentName,
    List<String>? documentNames,
    String? caption,
    String? status,
    String? type,
  }) {
    return AdminResultProofItem(
      id: id ?? this.id,
      country: country ?? this.country,
      countryType: countryType ?? this.countryType,
      provider: provider ?? this.provider,
      segment: segment ?? this.segment,
      drawDate: drawDate ?? this.drawDate,
      firstPrize: firstPrize ?? this.firstPrize,
      secondPrize: secondPrize ?? this.secondPrize,
      thirdPrize: thirdPrize ?? this.thirdPrize,
      proofUrl: proofUrl ?? this.proofUrl,
      proofUrls: proofUrls ?? this.proofUrls,
      documentName: documentName ?? this.documentName,
      documentNames: documentNames ?? this.documentNames,
      caption: caption ?? this.caption,
      status: status ?? this.status,
      type: type ?? this.type,
    );
  }

  factory AdminResultProofItem.fromJson(Map<String, dynamic> json) {
    CountryType type = CountryType.malaysia;
    final c = (json['countryType'] ?? json['country'] ?? '').toString().toLowerCase();
    if (c.contains('singapore')) {
      type = CountryType.singapore;
    } else if (c.contains('india')) {
      type = CountryType.india;
    }

    final singleProof = (json['proof_url'] ?? json['proofUrl'])?.toString();
    final rawUrls = json['proof_urls'] ?? json['proofUrls'];
    final List<String> parsedUrls = rawUrls is List
        ? rawUrls.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList()
        : (singleProof != null && singleProof.trim().isNotEmpty ? [singleProof.trim()] : const []);

    final singleDoc = (json['document_name'] ?? json['documentName'])?.toString();
    final rawDocs = json['document_names'] ?? json['documentNames'];
    final List<String> parsedDocs = rawDocs is List
        ? rawDocs.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList()
        : (singleDoc != null && singleDoc.trim().isNotEmpty ? [singleDoc.trim()] : const []);

    return AdminResultProofItem(
      id: json['id']?.toString() ?? '',
      country: json['country']?.toString() ?? 'Malaysia',
      countryType: type,
      provider: json['provider']?.toString() ?? 'Magnum / Sports Toto / MPT',
      segment: json['segment']?.toString(),
      drawDate: (json['draw_date'] ?? json['drawDate'])?.toString() ?? AppDateUtils.todayDisplayDate(),
      firstPrize: (json['first_prize'] ?? json['firstPrize'])?.toString() ?? '',
      secondPrize: (json['second_prize'] ?? json['secondPrize'])?.toString() ?? '',
      thirdPrize: (json['third_prize'] ?? json['thirdPrize'])?.toString() ?? '',
      proofUrl: parsedUrls.isNotEmpty ? parsedUrls.first : singleProof,
      proofUrls: parsedUrls,
      documentName: parsedDocs.isNotEmpty ? parsedDocs.first : singleDoc,
      documentNames: parsedDocs,
      caption: json['caption']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Published',
      type: json['type']?.toString() ?? '4D',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'country': country,
        'provider': provider,
        'segment': segment,
        'draw_date': drawDate,
        'first_prize': firstPrize,
        'second_prize': secondPrize,
        'third_prize': thirdPrize,
        'proof_url': proofUrl,
        'proof_urls': proofUrls,
        'document_name': documentName,
        'document_names': documentNames,
        'caption': caption,
        'status': status,
        'type': type,
      };
}

class AdminNotificationItem {
  final String id;
  final String title;
  final String message;
  final String audience;
  final String scheduledAt;
  final String sentAt;
  final String status; // 'Sent' or 'Scheduled'

  const AdminNotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.audience,
    required this.scheduledAt,
    required this.sentAt,
    required this.status,
  });

  AdminNotificationItem copyWith({
    String? id,
    String? title,
    String? message,
    String? audience,
    String? scheduledAt,
    String? sentAt,
    String? status,
  }) {
    return AdminNotificationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      audience: audience ?? this.audience,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      sentAt: sentAt ?? this.sentAt,
      status: status ?? this.status,
    );
  }

  factory AdminNotificationItem.fromJson(Map<String, dynamic> json) {
    return AdminNotificationItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      audience: json['audience']?.toString() ?? 'All Countries',
      scheduledAt: (json['scheduled_at'] ?? json['scheduledAt'])?.toString() ?? '—',
      sentAt: (json['sent_at'] ?? json['sentAt'])?.toString() ?? '—',
      status: json['status']?.toString() ?? 'Sent',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'audience': audience,
        'scheduled_at': scheduledAt,
        'sent_at': sentAt,
        'status': status,
      };
}

class AdminAppContentItem {
  final String id;
  final String contentType; // 'welcome', 'about_us', 'terms', 'privacy'
  final String title;
  final String content;
  final String? logoUrl;
  final String updatedAt;

  const AdminAppContentItem({
    required this.id,
    required this.contentType,
    required this.title,
    required this.content,
    this.logoUrl,
    required this.updatedAt,
  });

  AdminAppContentItem copyWith({
    String? id,
    String? contentType,
    String? title,
    String? content,
    String? logoUrl,
    String? updatedAt,
  }) {
    return AdminAppContentItem(
      id: id ?? this.id,
      contentType: contentType ?? this.contentType,
      title: title ?? this.title,
      content: content ?? this.content,
      logoUrl: logoUrl ?? this.logoUrl,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory AdminAppContentItem.fromJson(Map<String, dynamic> json) {
    return AdminAppContentItem(
      id: json['id'] as String? ?? '',
      contentType: (json['content_type'] ?? json['contentType']) as String? ?? 'about_us',
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      logoUrl: (json['logo_url'] ?? json['logoUrl']) as String?,
      updatedAt: (json['updated_at'] ?? json['updatedAt']) as String? ?? AppDateUtils.todayDisplayDate(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'contentType': contentType,
        'content_type': contentType,
        'title': title,
        'content': content,
        'logoUrl': logoUrl,
        'logo_url': logoUrl,
        'updatedAt': updatedAt,
        'updated_at': updatedAt,
      };
}

class AdminRoleItem {
  final String id;
  final String roleName;
  final String description;
  final bool isActive;

  const AdminRoleItem({
    required this.id,
    required this.roleName,
    required this.description,
    required this.isActive,
  });

  AdminRoleItem copyWith({
    String? id,
    String? roleName,
    String? description,
    bool? isActive,
  }) {
    return AdminRoleItem(
      id: id ?? this.id,
      roleName: roleName ?? this.roleName,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
    );
  }

  factory AdminRoleItem.fromJson(Map<String, dynamic> json) {
    return AdminRoleItem(
      id: json['id']?.toString() ?? '',
      roleName: (json['role_name'] ?? json['roleName'])?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      isActive: (json['is_active'] ?? json['isActive']) as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'role_name': roleName,
        'description': description,
        'is_active': isActive,
      };
}

class AdminSettingsModel {
  final String adminName;
  final String adminEmail;
  final String supportEmail;
  final bool maintenanceMode;
  final List<AdminRoleItem> roles;

  const AdminSettingsModel({
    required this.adminName,
    required this.adminEmail,
    required this.supportEmail,
    required this.maintenanceMode,
    required this.roles,
  });

  AdminSettingsModel copyWith({
    String? adminName,
    String? adminEmail,
    String? supportEmail,
    bool? maintenanceMode,
    List<AdminRoleItem>? roles,
  }) {
    return AdminSettingsModel(
      adminName: adminName ?? this.adminName,
      adminEmail: adminEmail ?? this.adminEmail,
      supportEmail: supportEmail ?? this.supportEmail,
      maintenanceMode: maintenanceMode ?? this.maintenanceMode,
      roles: roles ?? this.roles,
    );
  }

  factory AdminSettingsModel.fromJson(Map<String, dynamic> json) {
    return AdminSettingsModel(
      adminName: (json['admin_name'] ?? json['adminName'])?.toString() ?? 'Admin',
      adminEmail: (json['admin_email'] ?? json['adminEmail'])?.toString() ?? 'admin@vbr.com',
      supportEmail: (json['support_email'] ?? json['supportEmail'])?.toString() ?? 'support@vbr.com',
      maintenanceMode: (json['maintenance_mode'] ?? json['maintenanceMode']) as bool? ?? false,
      roles: (json['roles'] as List<dynamic>? ?? [])
          .map((e) => AdminRoleItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'admin_name': adminName,
        'admin_email': adminEmail,
        'support_email': supportEmail,
        'maintenance_mode': maintenanceMode,
        'roles': roles.map((e) => e.toJson()).toList(),
      };
}
