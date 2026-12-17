import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../core/services/api_service.dart';
import '../../modules/admin/controllers/admin_controller.dart';
import '../models/admin_model.dart';
import '../models/auth_model.dart';
import 'admin_repository.dart';

abstract class IAuthRepository {
  Future<AuthResponse> login({
    required String email,
    required String password,
  });

  Future<AuthResponse> register({
    required String fullName,
    required String email,
    required String phone,
    String? countryCode,
    required String password,
  });

  Future<AuthResponse> forgotPassword({
    required String identifier,
  });

  Future<AuthResponse> refreshToken(String refreshToken);

  Future<AuthResponse> verifyEmail({
    required String email,
    String? code,
  });

  Future<void> logout({String? refreshToken});
}

class DynamicStoredUser {
  final String userId;
  final String name;
  final String email;
  final String phone;
  final String password;
  final String registrationDate;
  final DateTime registrationTimestamp;
  String lastLoginDateTime;
  DateTime lastLoginTimestamp;
  String accountStatus;
  bool isEmailVerified;

  DynamicStoredUser({
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    required this.registrationDate,
    required this.registrationTimestamp,
    required this.lastLoginDateTime,
    required this.lastLoginTimestamp,
    this.accountStatus = 'Active',
    this.isEmailVerified = false,
  });

  AdminUserActivityItem toAdminUserActivityItem() {
    return AdminUserActivityItem(
      userId: userId,
      userName: name,
      email: email,
      mobileNumber: phone,
      registrationDate: registrationDate,
      lastLoginDateTime: lastLoginDateTime,
      lastLoginTimestamp: lastLoginTimestamp,
      accountStatus: accountStatus,
    );
  }

  UserModel toUserModel() {
    return UserModel(
      id: userId,
      name: name,
      email: email,
      phone: phone,
      token: 'vbr_access_token_${lastLoginTimestamp.millisecondsSinceEpoch}',
      accessToken: 'vbr_access_token_${lastLoginTimestamp.millisecondsSinceEpoch}',
      refreshToken: 'vbr_refresh_token_${lastLoginTimestamp.millisecondsSinceEpoch}',
      isEmailVerified: isEmailVerified,
      isVip: false,
      accountStatus: accountStatus,
      registrationDate: registrationDate,
      lastLoginDateTime: lastLoginDateTime,
    );
  }
}

class AuthRepository implements IAuthRepository {
  final IApiService? apiService;
  final Map<String, DynamicStoredUser> _usersByEmail = {};
  int _userCounter = 1000;

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  AuthRepository({IApiService? apiService})
      : apiService = apiService ??
            (Get.isRegistered<IApiService>() ? Get.find<IApiService>() : null);

  static String formatDateTime(DateTime dt) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final day = dt.day.toString().padLeft(2, '0');
    final month = months[dt.month - 1];
    final year = dt.year.toString();
    int hour = dt.hour;
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    final hourStr = hour.toString().padLeft(2, '0');
    return '$day $month $year, $hourStr:$minute $ampm';
  }

  static Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return <String, dynamic>{};
  }

  static ({Map<String, dynamic> raw, Map<String, dynamic> body, bool success}) _parseApiBody(dynamic resBody) {
    final raw = _asMap(resBody);
    final unwrapped = ApiService.unwrapData(raw);
    final body = unwrapped is Map ? _asMap(unwrapped) : raw;
    final success = raw['success'] == true || body['success'] == true;
    return (raw: raw, body: body, success: success);
  }

  AuthResponse _connectionFailure(
    String operation, {
    Response? res,
    Object? error,
    String fallback =
        'Unable to connect to server. Please check your internet connection and try again.',
  }) {
    debugPrint(
      '[AuthRepository] $operation failed: status=${res?.statusCode}, statusText=${res?.statusText}, error=$error',
    );
    return AuthResponse.failure(
      message: ApiService.classifyConnectionError(res, fallback: fallback),
    );
  }

  void _syncWithAdmin(AdminUserActivityItem activityItem) {
    if (Get.isRegistered<IAdminRepository>()) {
      final adminRepo = Get.find<IAdminRepository>();
      adminRepo.recordUserLogin(activityItem);
    }
    if (Get.isRegistered<AdminController>()) {
      Get.find<AdminController>().recordUserLogin(activityItem);
    }
  }

  @override
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty) {
      return AuthResponse.failure(message: 'Please enter your email address');
    }
    if (!_emailRegex.hasMatch(cleanEmail)) {
      return AuthResponse.failure(message: 'Please enter a valid email address');
    }
    if (password.trim().isEmpty) {
      return AuthResponse.failure(message: 'Password is required');
    }
    if (password.length < 6) {
      return AuthResponse.failure(message: 'Password must be at least 6 characters');
    }

    // 1. Call real backend API when configured
    if (apiService != null) {
      try {
        final res = await apiService!.postRequest('/auth/login', {
          'email': cleanEmail,
          'identifier': cleanEmail,
          'password': password,
        });

        if (res.body != null) {
          final parsed = _parseApiBody(res.body);
          final raw = parsed.raw;
          final body = parsed.body;

          if (res.isOk && parsed.success) {
            final uMap = body['user'] is Map ? _asMap(body['user']) : body;
            final user = UserModel.fromJson(uMap).copyWith(
              token: (body['token'] ?? body['accessToken'])?.toString(),
              accessToken: (body['accessToken'] ?? body['token'])?.toString(),
              refreshToken: body['refreshToken']?.toString(),
            );
            final activityItem = AdminUserActivityItem.fromJson(uMap);
            _syncWithAdmin(activityItem);

            return AuthResponse.success(
              message: (body['message'] ?? raw['message'] ?? 'Login successful').toString(),
              user: user,
              token: user.token,
              accessToken: user.accessToken,
              refreshToken: user.refreshToken,
            );
          } else if (raw['message'] != null || body['message'] != null) {
            return AuthResponse.failure(
              message: ApiService.extractErrorMessage(
                raw,
                ApiService.extractErrorMessage(body, 'Invalid email or password.'),
              ),
            );
          }
        }
        return _connectionFailure('login', res: res);
      } catch (e) {
        return _connectionFailure('login', error: e);
      }
    }

    // 2. Local in-memory store ONLY when apiService is not injected (unit tests)
    final existing = _usersByEmail[cleanEmail];
    if (existing == null || existing.password != password) {
      return AuthResponse.failure(
        message: 'Invalid email or password. Please check your credentials.',
      );
    }

    final now = DateTime.now();
    existing.lastLoginDateTime = formatDateTime(now);
    existing.lastLoginTimestamp = now;
    final user = existing.toUserModel();
    final activityItem = existing.toAdminUserActivityItem();
    _syncWithAdmin(activityItem);

    return AuthResponse.success(
      message: 'Login successful',
      user: user,
      token: user.token,
      accessToken: user.accessToken,
      refreshToken: user.refreshToken,
    );
  }

  @override
  Future<AuthResponse> register({
    required String fullName,
    required String email,
    required String phone,
    String? countryCode,
    required String password,
  }) async {
    final trimmedName = fullName.trim();
    final trimmedEmail = email.trim().toLowerCase();
    final trimmedPhone = phone.trim();

    if (trimmedName.isEmpty) {
      return AuthResponse.failure(message: 'Full Name is required');
    }
    if (trimmedEmail.isEmpty || !_emailRegex.hasMatch(trimmedEmail)) {
      return AuthResponse.failure(message: 'Valid Email Address is required');
    }
    if (trimmedPhone.isEmpty) {
      return AuthResponse.failure(message: 'Mobile Number is required');
    }
    if (password.length < 6) {
      return AuthResponse.failure(message: 'Password must be at least 6 characters');
    }

    // 1. Call real backend API when configured
    if (apiService != null) {
      try {
        final res = await apiService!.postRequest('/auth/register', {
          'fullName': trimmedName,
          'email': trimmedEmail,
          'phone': trimmedPhone,
          'mobileNumber': trimmedPhone,
          if (countryCode != null && countryCode.isNotEmpty) 'countryCode': countryCode,
          'password': password,
        });

        if (res.body != null) {
          final parsed = _parseApiBody(res.body);
          final raw = parsed.raw;
          final body = parsed.body;

          if (res.isOk && parsed.success) {
            final uMap = body['user'] is Map ? _asMap(body['user']) : body;
            final user = UserModel.fromJson(uMap).copyWith(
              token: (body['token'] ?? body['accessToken'])?.toString(),
              accessToken: (body['accessToken'] ?? body['token'])?.toString(),
              refreshToken: body['refreshToken']?.toString(),
            );
            final activityItem = AdminUserActivityItem.fromJson(uMap);
            _syncWithAdmin(activityItem);

            return AuthResponse.success(
              message: (body['message'] ?? raw['message'] ?? 'Account registered successfully').toString(),
              user: user,
              token: user.token,
              accessToken: user.accessToken,
              refreshToken: user.refreshToken,
            );
          } else if (raw['message'] != null || body['message'] != null) {
            return AuthResponse.failure(
              message: ApiService.extractErrorMessage(
                raw,
                ApiService.extractErrorMessage(body, 'Registration failed.'),
              ),
            );
          }
        }
        return _connectionFailure('register', res: res);
      } catch (e) {
        return _connectionFailure('register', error: e);
      }
    }

    // 2. Local in-memory store ONLY when apiService is not injected (unit tests)
    if (_usersByEmail.containsKey(trimmedEmail)) {
      return AuthResponse.failure(
        message: 'An account with this email already exists. Please login.',
      );
    }

    final now = DateTime.now();
    final formattedNow = formatDateTime(now);
    _userCounter++;
    final newUser = DynamicStoredUser(
      userId: 'USR-$_userCounter',
      name: trimmedName,
      email: trimmedEmail,
      phone: trimmedPhone,
      password: password,
      registrationDate: formattedNow,
      registrationTimestamp: now,
      lastLoginDateTime: formattedNow,
      lastLoginTimestamp: now,
      accountStatus: 'Active',
    );
    _usersByEmail[trimmedEmail] = newUser;
    final user = newUser.toUserModel();
    final activityItem = newUser.toAdminUserActivityItem();
    _syncWithAdmin(activityItem);

    return AuthResponse.success(
      message: 'Account created successfully! Please login.',
      user: user,
      token: user.token,
      accessToken: user.accessToken,
      refreshToken: user.refreshToken,
    );
  }

  @override
  Future<AuthResponse> refreshToken(String refreshToken) async {
    final cleanToken = refreshToken.trim();
    if (cleanToken.isEmpty) {
      return AuthResponse.failure(message: 'Refresh token is required');
    }

    if (apiService != null) {
      try {
        final res = await apiService!.postRequest('/auth/refresh', {
          'refreshToken': cleanToken,
        });
        if (res.body != null) {
          final parsed = _parseApiBody(res.body);
          final raw = parsed.raw;
          final body = parsed.body;
          if (res.isOk && parsed.success) {
            final uMap = body['user'] is Map ? _asMap(body['user']) : body;
            final user = UserModel.fromJson(uMap).copyWith(
              token: (body['token'] ?? body['accessToken'])?.toString(),
              accessToken: (body['accessToken'] ?? body['token'])?.toString(),
              refreshToken: (body['refreshToken'] ?? cleanToken).toString(),
            );
            return AuthResponse.success(
              message: (body['message'] ?? raw['message'] ?? 'Token refreshed successfully').toString(),
              user: user,
              token: user.token,
              accessToken: user.accessToken,
              refreshToken: user.refreshToken,
            );
          } else if (raw['message'] != null || body['message'] != null) {
            return AuthResponse.failure(
              message: ApiService.extractErrorMessage(
                raw,
                ApiService.extractErrorMessage(body, 'Token refresh failed'),
              ),
              isUnauthorized: res.statusCode == 401 || res.statusCode == 403,
            );
          } else if (res.statusCode == 401 || res.statusCode == 403) {
            return AuthResponse.failure(
              message: 'Session expired. Please login again.',
              isUnauthorized: true,
            );
          }
        }
      } catch (e) {
        return AuthResponse.failure(message: 'Session refresh failed. Please login again.');
      }
    }

    return AuthResponse.failure(message: 'Token refresh failed');
  }

  @override
  Future<AuthResponse> verifyEmail({
    required String email,
    String? code,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty) {
      return AuthResponse.failure(message: 'Email address is required');
    }

    if (apiService != null) {
      try {
        final res = await apiService!.postRequest('/auth/verify-email', {
          'email': cleanEmail,
          'code': code ?? '',
        });
        if (res.body != null) {
          final body = res.body is Map ? Map<String, dynamic>.from(res.body as Map) : <String, dynamic>{};
          if (res.isOk && body['success'] == true) {
            final uMap = body['user'] is Map ? Map<String, dynamic>.from(body['user'] as Map) : body;
            final user = UserModel.fromJson(uMap);
            return AuthResponse.success(
              message: (body['message'] ?? 'Email verified successfully').toString(),
              user: user,
            );
          } else if (body['message'] != null) {
            return AuthResponse.failure(message: body['message'].toString());
          }
        }
      } catch (e) {
        return AuthResponse.failure(message: 'Email verification failed.');
      }
    }

    return AuthResponse.failure(message: 'Email verification unavailable');
  }

  @override
  Future<void> logout({String? refreshToken}) async {
    if (apiService != null) {
      try {
        await apiService!.postRequest('/auth/logout', {
          if (refreshToken != null && refreshToken.isNotEmpty) 'refreshToken': refreshToken,
        });
      } catch (_) {}
    }
  }

  @override
  Future<AuthResponse> forgotPassword({
    required String identifier,
  }) async {
    final cleanId = identifier.trim();
    if (cleanId.isEmpty) {
      return AuthResponse.failure(message: 'Please enter your registered email address');
    }

    if (apiService != null) {
      try {
        final res = await apiService!.postRequest('/auth/forgot-password', {
          'email': cleanId.toLowerCase(),
          'identifier': cleanId,
        });
        if (res.body != null) {
          final parsed = _parseApiBody(res.body);
          final raw = parsed.raw;
          final body = parsed.body;
          if (res.isOk && parsed.success) {
            return AuthResponse.success(
              message: (body['message'] ?? raw['message'] ?? 'Password reset link sent successfully to $cleanId').toString(),
            );
          } else if (raw['message'] != null || body['message'] != null) {
            return AuthResponse.failure(
              message: ApiService.extractErrorMessage(
                raw,
                ApiService.extractErrorMessage(body, 'Unable to connect to server. Please try again.'),
              ),
            );
          }
        }
        return _connectionFailure(
          'forgotPassword',
          res: res,
          fallback: 'Unable to connect to server. Please try again.',
        );
      } catch (e) {
        return _connectionFailure(
          'forgotPassword',
          error: e,
          fallback: 'Unable to connect to server. Please try again.',
        );
      }
    }

    return AuthResponse.success(
      message: 'Password reset link sent successfully to $cleanId',
    );
  }
}
