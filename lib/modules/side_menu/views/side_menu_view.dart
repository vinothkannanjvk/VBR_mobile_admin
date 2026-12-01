import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/background_scaffold.dart';
import '../../../data/providers/app_provider.dart';
import '../../../data/repositories/app_repository.dart';
import '../controllers/side_menu_controller.dart';

class SideMenuView extends GetView<SideMenuController> {
  final String currentRoute;
  final bool isDrawer;

  const SideMenuView({
    super.key,
    this.currentRoute = AppRoutes.sideMenu,
    this.isDrawer = false,
  });

  @override
  SideMenuController get controller {
    if (Get.isRegistered<SideMenuController>()) {
      return Get.find<SideMenuController>();
    }
    return Get.put(
      SideMenuController(
        repository: Get.isRegistered<AppRepository>()
            ? Get.find<AppRepository>()
            : AppRepository(provider: AppProvider()),
      ),
      permanent: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuContent = SafeArea(
      child: Column(
        children: [
          // User Profile Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFF1B325E), width: 1),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.goldLight, width: 2),
                    color: const Color(0xFF0F224D),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 32,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Obx(() {
                    final profile = controller.currentProfile;
                    final displayName = (profile['name'] ?? '').toString().trim();
                    final displayContact = (profile['email'] ?? '').toString().trim().isNotEmpty
                        ? profile['email'].toString().trim()
                        : (profile['phone'] ?? '').toString().trim();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName.isNotEmpty ? displayName : 'VBR Member',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        if (displayContact.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            displayContact,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF8CA3C7),
                            ),
                          ),
                        ],
                      ],
                    );
                  }),
                ),
              ],
            ),
          ),

          // Navigation Items List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              children: [
                // Country Selection (Directly above Settings)
                _drawerItem(
                  icon: Icons.public_rounded,
                  title: 'Country Selection',
                  isSelected: currentRoute == AppRoutes.selectCountry,
                  onTap: () {
                    if (isDrawer) {
                      Navigator.of(context).pop();
                    }
                    controller.navigateTo(AppRoutes.selectCountry);
                  },
                ),

                // 1. Settings
                _drawerItem(
                  icon: Icons.settings_rounded,
                  title: 'Settings',
                  isSelected: currentRoute == AppRoutes.settings,
                  onTap: () {
                    if (isDrawer) {
                      Navigator.of(context).pop();
                    }
                    controller.navigateTo(AppRoutes.settings);
                  },
                ),

                // 2. Notifications
                _drawerItem(
                  icon: Icons.notifications_rounded,
                  title: 'Notifications',
                  hasBadge: true,
                  isSelected: currentRoute == AppRoutes.notifications,
                  onTap: () {
                    if (isDrawer) {
                      Navigator.of(context).pop();
                    }
                    controller.navigateTo(AppRoutes.notifications);
                  },
                ),

                // 3. About Us
                _drawerItem(
                  icon: Icons.info_outline_rounded,
                  title: 'About Us',
                  isSelected: currentRoute == AppRoutes.aboutUs,
                  onTap: () {
                    if (isDrawer) {
                      Navigator.of(context).pop();
                    }
                    controller.navigateTo(AppRoutes.aboutUs);
                  },
                ),

                // 4. Terms and Conditions
                _drawerItem(
                  icon: Icons.article_outlined,
                  title: 'Terms and Conditions',
                  isSelected: currentRoute == AppRoutes.terms,
                  onTap: () {
                    if (isDrawer) {
                      Navigator.of(context).pop();
                    }
                    controller.navigateTo(AppRoutes.terms);
                  },
                ),

                // 5. Privacy Policy
                _drawerItem(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  isSelected: currentRoute == AppRoutes.privacy,
                  onTap: () {
                    if (isDrawer) {
                      Navigator.of(context).pop();
                    }
                    controller.navigateTo(AppRoutes.privacy);
                  },
                ),

                // 6. Logout
                _drawerItem(
                  icon: Icons.logout_rounded,
                  title: 'Logout',
                  iconColor: Colors.redAccent,
                  textColor: Colors.redAccent,
                  onTap: () {
                    if (isDrawer) {
                      Navigator.of(context).pop();
                    }
                    controller.openLogout();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (isDrawer) {
      final drawerWidth = (MediaQuery.of(context).size.width * 0.82).clamp(280.0, 320.0);
      return Drawer(
        backgroundColor: const Color(0xFF071126),
        width: drawerWidth,
        child: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.backgroundGradient,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: NeonWavesPainter(),
                  ),
                ),
              ),
              menuContent,
            ],
          ),
        ),
      );
    }

    return BackgroundScaffold(
      hasDrawer: false,
      appBar: const AppTopBar(
        title: 'Side Menu (Drawer)',
        showBackButton: true,
        showMenuButton: false,
      ),
      body: menuContent,
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isSelected = false,
    bool hasBadge = false,
    Color? iconColor,
    Color? textColor,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.goldPrimary : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        dense: true,
        leading: Icon(
          icon,
          size: 20,
          color: isSelected
              ? Colors.black
              : (iconColor ?? const Color(0xFFC7D7F0)),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected
                ? Colors.black
                : (textColor ?? Colors.white),
          ),
        ),
        trailing: hasBadge
            ? Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                ),
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}
