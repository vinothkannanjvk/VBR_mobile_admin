import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/theme/app_colors.dart';

class SettingsController extends GetxController {
  static const String defaultLanguage = 'English';
  static const List<String> availableLanguages = <String>[defaultLanguage];

  final RxBool notificationsEnabled = true.obs;
  final RxString currentLanguage = defaultLanguage.obs;
  final RxString currentTheme = 'Dark'.obs;
  final RxString cacheSize = '12.5 MB'.obs;

  void toggleNotifications(bool value) {
    notificationsEnabled.value = value;
  }

  void setLanguage(String lang) {
    currentLanguage.value = availableLanguages.contains(lang) ? lang : defaultLanguage;
  }

  void clearCache() {
    cacheSize.value = '0.0 KB';
    Get.snackbar(
      'Cache Cleared',
      'All local cache has been cleared successfully!',
      backgroundColor: AppColors.goldPrimary,
      colorText: Colors.black,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  void showLanguageDialog() {
    Get.dialog(
      SimpleDialog(
        backgroundColor: const Color(0xFF0C1935),
        title: const Text('Select Language', style: TextStyle(color: AppColors.goldLight)),
        children: availableLanguages.map((lang) {
          return SimpleDialogOption(
            onPressed: () {
              setLanguage(lang);
              Get.back();
            },
            child: Obx(() => Text(
              lang,
              style: TextStyle(
                color: currentLanguage.value == lang ? AppColors.goldLight : Colors.white70,
                fontWeight: currentLanguage.value == lang ? FontWeight.bold : FontWeight.normal,
              ),
            )),
          );
        }).toList(),
      ),
    );
  }
}

