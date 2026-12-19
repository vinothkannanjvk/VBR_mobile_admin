import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/services/session_service.dart';
import '../../../data/models/notification_model.dart';
import '../../../data/repositories/app_repository.dart';

class NotificationsController extends GetxController with WidgetsBindingObserver {
  final AppRepository repository;
  final SessionService? sessionService;

  NotificationsController({
    required this.repository,
    SessionService? sessionService,
  }) : sessionService = sessionService ??
            (Get.isRegistered<SessionService>() ? Get.find<SessionService>() : null);

  final RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isUpdating = false.obs;
  final RxnString errorMessage = RxnString();
  final Set<String> _localReadIds = <String>{};
  int _loadGeneration = 0;

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  bool _isMarkedRead(String id) {
    final clean = id.trim();
    if (clean.isEmpty) return false;
    return _localReadIds.contains(clean) ||
        (sessionService?.isNotificationRead(clean) ?? false);
  }

  void _recordReadIds(Iterable<String> ids) {
    final cleanIds = <String>[];
    for (final rawId in ids) {
      final clean = rawId.trim();
      if (clean.isNotEmpty) {
        _localReadIds.add(clean);
        cleanIds.add(clean);
      }
    }
    if (cleanIds.isNotEmpty) {
      sessionService?.markNotificationsRead(cleanIds);
    }
  }

  List<NotificationModel> _applyReadState(List<NotificationModel> items) {
    return items
        .map((n) => (!n.isRead && _isMarkedRead(n.id)) ? n.copyWith(isRead: true) : n)
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    if (notifications.isEmpty) {
      final country = sessionService?.selectedCountry.value;
      final initialList = _applyReadState(
        repository.getNotifications().where((n) {
          if (country == null || country.isEmpty || country.toLowerCase() == 'all') return true;
          final aud = n.audience.toLowerCase();
          return aud == 'all' ||
              aud == 'all countries' ||
              aud.contains(country.toLowerCase()) ||
              country.toLowerCase().contains(aud);
        }).toList(),
      );
      if (initialList.isNotEmpty) {
        notifications.assignAll(initialList);
      }
      loadNotifications();
    }
  }

  @override
  void onReady() {
    super.onReady();
    if (!Get.testMode) {
      refreshNotifications();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !Get.testMode) {
      refreshNotifications();
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  Future<void> loadNotifications({
    bool showLoading = true,
    bool showPushAlert = true,
  }) async {
    if (isLoading.value && !showLoading) return;
    final gen = ++_loadGeneration;
    if (showLoading || notifications.isEmpty) {
      isLoading.value = true;
    }
    errorMessage.value = null;
    try {
      await sessionService?.ensureReadNotificationsLoaded();
      for (final existing in notifications) {
        if (existing.isRead && existing.id.trim().isNotEmpty) {
          _localReadIds.add(existing.id.trim());
        }
      }
      final country = sessionService?.selectedCountry.value;
      final live = _applyReadState(
        await repository.fetchNotifications(country: country),
      ).map((n) => n.forCountry(country)).toList();
      if (gen != _loadGeneration) return;
      if (showPushAlert && notifications.isNotEmpty && live.isNotEmpty) {
        final existingIds = notifications.map((e) => e.id).toSet();
        final newItems = live
            .where((e) => !e.isRead && !existingIds.contains(e.id))
            .toList();
        if (newItems.isNotEmpty) {
          triggerPushNotificationAlert(newItems.first);
        }
      }
      notifications.assignAll(live);
    } catch (_) {
      if (gen == _loadGeneration && (showLoading || notifications.isEmpty)) {
        errorMessage.value = 'Unable to fetch the latest notifications.';
      }
    } finally {
      if (gen == _loadGeneration) {
        isLoading.value = false;
      }
    }
  }

  Future<void> refreshNotifications({bool showPushAlert = true}) async {
    await loadNotifications(showLoading: false, showPushAlert: showPushAlert);
  }

  Future<void> markAsRead(String id) async {
    final cleanId = id.trim();
    if (cleanId.isEmpty) return;

    _recordReadIds([cleanId]);

    final index = notifications.indexWhere((n) => n.id == cleanId);
    if (index >= 0 && !notifications[index].isRead) {
      notifications[index] = notifications[index].copyWith(isRead: true);
      notifications.refresh();
    }

    await repository.markNotificationAsRead(cleanId);
  }

  Future<void> markAllAsRead() async {
    if (isUpdating.value || notifications.isEmpty) return;
    isUpdating.value = true;
    try {
      _recordReadIds(notifications.map((n) => n.id));
      for (int i = 0; i < notifications.length; i++) {
        notifications[i] = notifications[i].copyWith(isRead: true);
      }
      notifications.refresh();
      await repository.markNotificationAsRead('all');
    } finally {
      isUpdating.value = false;
    }
  }

  void triggerPushNotificationAlert(NotificationModel item) {
    if (Get.testMode) return;
    Get.snackbar(
      item.title,
      item.subtitle,
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFF0C1E44),
      colorText: Colors.white,
      borderColor: AppColors.goldBorder,
      borderWidth: 1.2,
      icon: Icon(item.icon, color: item.iconColor, size: 24),
      margin: const EdgeInsets.all(12),
      borderRadius: 14,
      duration: const Duration(seconds: 4),
      onTap: (_) => markAsRead(item.id),
    );
  }
}
