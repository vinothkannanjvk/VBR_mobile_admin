import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_banner_ad_widget.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/background_scaffold.dart';
import '../controllers/settings_controller.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      appBar: const AppTopBar(
        title: 'Settings',
        showBackButton: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              // Notification Item
              _settingRow(
                icon: Icons.notifications_rounded,
                title: 'Notification',
                trailing: Obx(() => Switch(
                  value: controller.notificationsEnabled.value,
                  activeColor: Colors.white,
                  activeTrackColor: const Color(0xFF00E676),
                  inactiveThumbColor: Colors.grey,
                  inactiveTrackColor: const Color(0xFF09142C),
                  onChanged: controller.toggleNotifications,
                )),
              ),

              const SizedBox(height: 14),

              // Language Item
              Obx(() => _settingRow(
                icon: Icons.language_rounded,
                title: 'Language',
                trailing: _chevronValue('${controller.currentLanguage.value} >'),
                onTap: controller.showLanguageDialog,
              )),

              const SizedBox(height: 14),

              // Theme Item
              Obx(() => _settingRow(
                icon: Icons.palette_rounded,
                title: 'Theme',
                trailing: _chevronValue('${controller.currentTheme.value} >'),
                onTap: () {
                  Get.snackbar(
                    'Theme Settings',
                    'Dark theme is active and optimized for AMOLED screens',
                    backgroundColor: AppColors.goldPrimary,
                    colorText: Colors.black,
                    snackPosition: SnackPosition.BOTTOM,
                    margin: const EdgeInsets.all(16),
                  );
                },
              )),

              const SizedBox(height: 14),

              // Clear Cache Item
              Obx(() => _settingRow(
                icon: Icons.delete_outline_rounded,
                title: 'Clear Cache',
                trailing: _chevronValue('${controller.cacheSize.value} >'),
                onTap: controller.clearCache,
              )),

              // Unused rectangular space: Banner Ad
              const Spacer(),
              const AppBannerAdWidget(),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _settingRow({
    required IconData icon,
    required String title,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0E1F42), Color(0xFF08142A)],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF1E3A70), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.goldLight),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _chevronValue(String value) {
    return Text(
      value,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF8CA3C7),
      ),
    );
  }
}

