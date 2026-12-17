class CountryDialCode {
  final String name;
  final String flag;
  final String dialCode;
  final String code;

  const CountryDialCode({
    required this.name,
    required this.flag,
    required this.dialCode,
    required this.code,
  });

  static const malaysia = CountryDialCode(
    name: 'Malaysia',
    flag: '🇲🇾',
    dialCode: '+60',
    code: 'MY',
  );

  static const singapore = CountryDialCode(
    name: 'Singapore',
    flag: '🇸🇬',
    dialCode: '+65',
    code: 'SG',
  );

  static const india = CountryDialCode(
    name: 'India',
    flag: '🇮🇳',
    dialCode: '+91',
    code: 'IN',
  );

  /// Only the three supported countries are allowed.
  static const List<CountryDialCode> supported = [
    malaysia,
    singapore,
    india,
  ];

  static CountryDialCode fromDialCode(String dialCode) {
    final clean = dialCode.trim();
    return supported.firstWhere(
      (c) => c.dialCode == clean,
      orElse: () => malaysia,
    );
  }
}

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? token;
  final String? accessToken;
  final String? refreshToken;
  final bool isEmailVerified;
  final bool isVip;
  final String? accountStatus;
  final String? registrationDate;
  final String? lastLoginDateTime;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.token,
    this.accessToken,
    this.refreshToken,
    this.isEmailVerified = false,
    this.isVip = false,
    this.accountStatus,
    this.registrationDate,
    this.lastLoginDateTime,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final tokenVal = (json['token'] ?? json['accessToken']) as String?;
    return UserModel(
      id: (json['userId'] ?? json['id'] ?? '').toString(),
      name: (json['userName'] ?? json['fullName'] ?? json['name'] ?? 'VBR User').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['mobileNumber'] ?? json['phone'] ?? '').toString(),
      token: tokenVal,
      accessToken: (json['accessToken'] ?? tokenVal)?.toString(),
      refreshToken: json['refreshToken'] as String?,
      isEmailVerified: json['isEmailVerified'] as bool? ?? false,
      isVip: json['isVip'] as bool? ?? false,
      accountStatus: json['accountStatus'] as String?,
      registrationDate: json['registrationDate'] as String?,
      lastLoginDateTime: json['lastLoginDateTime'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': id,
      'name': name,
      'userName': name,
      'email': email,
      'phone': phone,
      'mobileNumber': phone,
      'token': token,
      'accessToken': accessToken ?? token,
      'refreshToken': refreshToken,
      'isEmailVerified': isEmailVerified,
      'isVip': isVip,
      'accountStatus': accountStatus,
      'registrationDate': registrationDate,
      'lastLoginDateTime': lastLoginDateTime,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? token,
    String? accessToken,
    String? refreshToken,
    bool? isEmailVerified,
    bool? isVip,
    String? accountStatus,
    String? registrationDate,
    String? lastLoginDateTime,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      token: token ?? this.token,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isVip: isVip ?? this.isVip,
      accountStatus: accountStatus ?? this.accountStatus,
      registrationDate: registrationDate ?? this.registrationDate,
      lastLoginDateTime: lastLoginDateTime ?? this.lastLoginDateTime,
    );
  }
}

class AuthResponse {
  final bool success;
  final String message;
  final UserModel? user;
  final String? token;
  final String? accessToken;
  final String? refreshToken;
  final bool isUnauthorized;

  const AuthResponse({
    required this.success,
    required this.message,
    this.user,
    this.token,
    this.accessToken,
    this.refreshToken,
    this.isUnauthorized = false,
  });

  factory AuthResponse.success({
    required String message,
    UserModel? user,
    String? token,
    String? accessToken,
    String? refreshToken,
  }) {
    return AuthResponse(
      success: true,
      message: message,
      user: user,
      token: token ?? accessToken,
      accessToken: accessToken ?? token,
      refreshToken: refreshToken,
    );
  }

  factory AuthResponse.failure({
    required String message,
    bool isUnauthorized = false,
  }) {
    return AuthResponse(
      success: false,
      message: message,
      isUnauthorized: isUnauthorized,
    );
  }
}
