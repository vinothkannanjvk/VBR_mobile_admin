import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import '../../app/routes/app_routes.dart';
import '../../data/models/auth_model.dart';
import 'push_notification_service.dart';
import 'session_storage.dart';

class SessionService extends GetxService {
  final ISessionStorage storage;

  SessionService({ISessionStorage? storage})
      : storage = storage ?? SessionStorageFactory.create();

  final RxBool isLoggedIn = false.obs;
  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  final RxnString selectedCountry = RxnString();
  final RxnString selectedSegment = RxnString();
  final RxnString accessToken = RxnString();
  final RxnString refreshToken = RxnString();

  static const String _readNotificationIdsKey = 'readNotificationIds';
  static const int _maxStoredReadNotificationIds = 500;
  final Set<String> readNotificationIds = <String>{};
  Future<void>? _readNotificationsLoadFuture;

  Future<void> ensureReadNotificationsLoaded() {
    return _readNotificationsLoadFuture ??= _loadReadNotifications();
  }

  Future<void> _loadReadNotifications() async {
    try {
      final raw = await storage.read(_readNotificationIdsKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            final clean = item?.toString().trim() ?? '';
            if (clean.isNotEmpty) {
              readNotificationIds.add(clean);
            }
          }
        }
      }
    } catch (_) {}
  }

  bool isNotificationRead(String id) {
    final clean = id.trim();
    if (clean.isEmpty) return false;
    return readNotificationIds.contains(clean);
  }

  Future<void> markNotificationsRead(Iterable<String> ids) async {
    var added = false;
    for (final rawId in ids) {
      final clean = rawId.trim();
      if (clean.isNotEmpty && readNotificationIds.add(clean)) {
        added = true;
      }
    }
    await ensureReadNotificationsLoaded();
    for (final rawId in ids) {
      final clean = rawId.trim();
      if (clean.isNotEmpty && readNotificationIds.add(clean)) {
        added = true;
      }
    }
    if (!added) return;
    while (readNotificationIds.length > _maxStoredReadNotificationIds) {
      readNotificationIds.remove(readNotificationIds.first);
    }
    try {
      await storage.write(
        _readNotificationIdsKey,
        jsonEncode(readNotificationIds.toList()),
      );
    } catch (_) {}
  }

  Future<void> markNotificationRead(String id) => markNotificationsRead([id]);

  Future<void> saveSession({
    required UserModel user,
    String? country,
    String? token,
    String? refreshToken,
  }) async {
    isLoggedIn.value = true;
    currentUser.value = user;
    if (country != null && country.isNotEmpty) {
      selectedCountry.value = country.toLowerCase();
    }
    if (token != null && token.isNotEmpty) {
      accessToken.value = token;
    } else if (user.token != null) {
      accessToken.value = user.token;
    }
    if (refreshToken != null && refreshToken.isNotEmpty) {
      this.refreshToken.value = refreshToken;
    } else if (user.refreshToken != null) {
      this.refreshToken.value = user.refreshToken;
    }

    await _persistCurrentSession();
    _syncPushToken();
  }

  void _syncPushToken() {
    if (!Get.testMode && Get.isRegistered<PushNotificationService>()) {
      unawaited(Get.find<PushNotificationService>().syncCurrentToken());
    }
  }

  Future<void> _persistCurrentSession() async {
    try {
      await storage.write('isLoggedIn', isLoggedIn.value ? 'true' : 'false');
      if (currentUser.value != null) {
        await storage.write('user', jsonEncode(currentUser.value!.toJson()));
      }
      if (accessToken.value != null) {
        await storage.write('token', accessToken.value!);
      }
      if (refreshToken.value != null) {
        await storage.write('refreshToken', refreshToken.value!);
      }
      if (selectedCountry.value != null) {
        await storage.write('selectedCountry', selectedCountry.value!);
      }
      if (selectedSegment.value != null) {
        await storage.write('selectedSegment', selectedSegment.value!);
      }
    } catch (_) {}
  }

  Future<bool> restoreSession() async {
    await ensureReadNotificationsLoaded();
    try {
      final loggedInStr = await storage.read('isLoggedIn');
      if (loggedInStr != 'true') {
        isLoggedIn.value = false;
        return false;
      }

      final userJson = await storage.read('user');
      if (userJson == null || userJson.isEmpty) {
        isLoggedIn.value = false;
        return false;
      }

      final decoded = jsonDecode(userJson);
      if (decoded is Map<String, dynamic>) {
        currentUser.value = UserModel.fromJson(decoded);
      } else if (decoded is Map) {
        currentUser.value = UserModel.fromJson(Map<String, dynamic>.from(decoded));
      }

      accessToken.value = await storage.read('token');
      refreshToken.value = await storage.read('refreshToken');
      final country = await storage.read('selectedCountry');
      if (country != null && country.isNotEmpty) {
        selectedCountry.value = country.toLowerCase();
      }
      final segment = await storage.read('selectedSegment');
      if (segment != null && segment.isNotEmpty) {
        selectedSegment.value = segment.toLowerCase();
      }

      isLoggedIn.value = currentUser.value != null;
      return isLoggedIn.value;
    } catch (_) {
      isLoggedIn.value = false;
      return false;
    }
  }

  Future<void> updateTokens({required String newAccessToken, String? newRefreshToken}) async {
    accessToken.value = newAccessToken;
    if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
      refreshToken.value = newRefreshToken;
    }
    if (currentUser.value != null) {
      currentUser.value = currentUser.value!.copyWith(
        token: newAccessToken,
        accessToken: newAccessToken,
        refreshToken: newRefreshToken ?? refreshToken.value,
      );
    }
    await _persistCurrentSession();
    _syncPushToken();
  }

  void updateSelectedCountry(String country) {
    selectedCountry.value = country.toLowerCase();
    storage.write('selectedCountry', country.toLowerCase());
    _syncPushToken();
  }

  void updateSelectedSegment(String segment) {
    selectedSegment.value = segment.toLowerCase();
    storage.write('selectedSegment', segment.toLowerCase());
  }

  Future<void> clearSession() async {
    isLoggedIn.value = false;
    currentUser.value = null;
    accessToken.value = null;
    refreshToken.value = null;
    selectedCountry.value = null;
    selectedSegment.value = null;
    try {
      await storage.clear();
      if (readNotificationIds.isNotEmpty) {
        await storage.write(
          _readNotificationIdsKey,
          jsonEncode(readNotificationIds.toList()),
        );
      }
    } catch (_) {}
  }

  String? get savedCountryRoute {
    final country = selectedCountry.value?.toLowerCase();
    if (country == 'malaysia') {
      return AppRoutes.countryHome;
    } else if (country == 'singapore') {
      return AppRoutes.pool;
    } else if (country == 'india') {
      return AppRoutes.indiaHome;
    }
    return null;
  }
}
