import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/routes/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../services/session_service.dart';
import 'vbr_logo.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool showLogo;
  final bool showBackButton;
  final VoidCallback? onBack;
  final bool showMenuButton;
  final VoidCallback? onMenu;
  final Widget? customCenter;
  final Widget? customTrailing;
  final Widget? customLeading;

  const AppTopBar({
    super.key,
    this.title,
    this.showLogo = true,
    this.showBackButton = true,
    this.onBack,
    this.showMenuButton = true,
    this.onMenu,
    this.customCenter,
    this.customTrailing,
    this.customLeading,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left Action: Back Button or Custom Leading
            SizedBox(
              width: 44,
              height: 44,
              child: customLeading ??
                  (showBackButton
                      ? IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          padding: EdgeInsets.zero,
                          tooltip: 'Back',
                          onPressed: onBack ?? () {
                            Get.back();
                          },
                        )
                      : const SizedBox.shrink()),
            ),

            // Center Content
            Expanded(
              child: Center(
                child: customCenter ??
                    (title != null
                        ? Text(
                            title!,
                            style: GoogleFonts.poppins(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              letterSpacing: 0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        : (showLogo
                            ? const VbrLogo(size: 0.85)
                            : const SizedBox.shrink())),
              ),
            ),

            // Right Trailing: Hamburger Menu Button (only when logged in) or Custom Trailing
            SizedBox(
              width: 44,
              height: 44,
              child: customTrailing ?? _buildTrailingMenuButton(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrailingMenuButton() {
    if (!showMenuButton) {
      return const SizedBox.shrink();
    }
    if (!Get.isRegistered<SessionService>()) {
      return const SizedBox.shrink();
    }
    final session = Get.find<SessionService>();
    return Obx(() {
      if (!session.isLoggedIn.value) {
        return const SizedBox.shrink();
      }
      return Builder(
        builder: (innerContext) => IconButton(
          icon: const Icon(
            Icons.menu_rounded,
            color: AppColors.goldLight,
            size: 24,
          ),
          padding: EdgeInsets.zero,
          tooltip: 'Menu',
          onPressed: onMenu ?? () {
            final scaffold = Scaffold.maybeOf(innerContext);
            if (scaffold != null && scaffold.hasDrawer) {
              scaffold.openDrawer();
            } else {
              Get.toNamed(AppRoutes.sideMenu);
            }
          },
        ),
      );
    });
  }
}
