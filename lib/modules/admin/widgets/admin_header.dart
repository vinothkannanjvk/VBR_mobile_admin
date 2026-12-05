import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/routes/admin_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/services/admin_session_service.dart';
import '../controllers/admin_controller.dart';

class AdminHeader extends StatelessWidget {
  final AdminController controller;
  final Widget? leadingActions;
  final Widget? trailingActions;

  const AdminHeader({
    super.key,
    required this.controller,
    this.leadingActions,
    this.trailingActions,
  });

  String _getTitle(AdminTab tab) {
    switch (tab) {
      case AdminTab.dashboard:
        return 'Dashboard';
      case AdminTab.predictions:
        return 'Prediction Numbers';
      case AdminTab.vipNumbers:
        return 'VIP Numbers';
      case AdminTab.weeklyMonthlyFollow:
        return 'Weekly and Monthly Follow Number';
      case AdminTab.resultsProof:
        return 'Results & Proof';
      case AdminTab.notifications:
        return 'Notifications';
      case AdminTab.appContent:
        return 'App Content';
      case AdminTab.settings:
        return 'Settings';
    }
  }

  String _getSubtitle(AdminTab tab) {
    switch (tab) {
      case AdminTab.dashboard:
        return 'Overview and quick management of mobile app content';
      case AdminTab.predictions:
        return 'Manage 3D & 4D base numbers for the mobile app';
      case AdminTab.vipNumbers:
        return 'Manage VIP Today Focus numbers for the mobile app';
      case AdminTab.weeklyMonthlyFollow:
        return 'Upload, preview, replace and save Weekly & Monthly Follow Number images';
      case AdminTab.resultsProof:
        return 'Manage draw results and upload official proof (result document/image)';
      case AdminTab.notifications:
        return 'Send push notifications to mobile app users';
      case AdminTab.appContent:
        return 'Manage mobile app content (Welcome, About Us, Terms & Conditions, Privacy Policy)';
      case AdminTab.settings:
        return 'Manage admin profile, security, app settings and access roles';
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 700;
    final isVeryNarrow = screenWidth < 460;

    return Obx(() {
      final tab = controller.currentTab.value;
      final isConnected = controller.mobileAppConnected.value;

      final statusPill = Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 8 : 10,
          vertical: isMobile ? 4 : 5,
        ),
        decoration: BoxDecoration(
          color: isConnected ? const Color(0xFF0B291A) : const Color(0xFF2E1313),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isConnected ? const Color(0xFF00E676) : const Color(0xFFFF5252),
            width: 1.1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isConnected ? const Color(0xFF00E676) : const Color(0xFFFF5252),
                boxShadow: isConnected
                    ? [
                        BoxShadow(
                          color: const Color(0xFF00E676).withOpacity(0.6),
                          blurRadius: 6,
                        )
                      ]
                    : null,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              isVeryNarrow
                  ? (isConnected ? 'Connected' : 'Offline')
                  : (isConnected ? 'Mobile App: Connected' : 'Mobile App: Offline'),
              style: GoogleFonts.poppins(
                fontSize: isMobile ? 10.5 : 11,
                fontWeight: FontWeight.w600,
                color: isConnected ? const Color(0xFF00E676) : const Color(0xFFFF5252),
              ),
            ),
          ],
        ),
      );

      final profilePill = PopupMenuButton<String>(
        color: const Color(0xFF0F2148),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: Color(0xFF1E3D75)),
        ),
        onSelected: (val) {
          if (val == 'logout') {
            if (Get.isRegistered<AdminSessionService>()) {
              Get.find<AdminSessionService>().clearAdminSession();
            }
            Get.offAllNamed(AdminRoutes.login);
          }
        },
        itemBuilder: (context) => [
          PopupMenuItem(
            enabled: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.currentAdminName.value,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
                Text(
                  controller.currentAdminEmail.value,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF8CA3C7),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const PopupMenuDivider(height: 1),
          PopupMenuItem(
            value: 'logout',
            child: Row(
              children: [
                const Icon(Icons.logout, color: Color(0xFFFF5252), size: 16),
                const SizedBox(width: 8),
                Text(
                  'Logout',
                  style: GoogleFonts.poppins(
                    color: const Color(0xFFFF5252),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 8 : 10,
            vertical: isMobile ? 4 : 5,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF0F2148),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF1E3D75), width: 1.1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.account_circle,
                size: 18,
                color: AppColors.goldLight,
              ),
              const SizedBox(width: 5),
              Text(
                controller.currentAdminName.value,
                style: GoogleFonts.poppins(
                  fontSize: isMobile ? 11 : 11.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.arrow_drop_down,
                size: 16,
                color: Color(0xFF8CA3C7),
              ),
            ],
          ),
        ),
      );

      if (isMobile) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: const BoxDecoration(
            color: Color(0xFF061026),
            border: Border(
              bottom: BorderSide(color: Color(0xFF132A54), width: 1.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  if (leadingActions != null) ...[
                    leadingActions!,
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'VBR ADMIN',
                          style: GoogleFonts.rajdhani(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.goldText,
                            letterSpacing: 0.8,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          _getTitle(tab),
                          style: GoogleFonts.poppins(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  statusPill,
                  const SizedBox(width: 6),
                  profilePill,
                  if (trailingActions != null) ...[
                    const SizedBox(width: 4),
                    trailingActions!,
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: EdgeInsets.only(left: leadingActions != null ? 44 : 0),
                child: Text(
                  _getSubtitle(tab),
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    color: const Color(0xFF8CA3C7),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      }

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: const BoxDecoration(
          color: Color(0xFF061026),
          border: Border(
            bottom: BorderSide(color: Color(0xFF132A54), width: 1.2),
          ),
        ),
        child: Row(
          children: [
            if (leadingActions != null) ...[
              leadingActions!,
              const SizedBox(width: 8),
            ],
            // Screen Title & Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'VBR Admin Panel',
                        style: GoogleFonts.rajdhani(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.goldText,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF385282),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _getTitle(tab),
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _getSubtitle(tab),
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF8CA3C7),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            if (trailingActions != null) ...[
              trailingActions!,
              const SizedBox(width: 14),
            ],

            statusPill,
            const SizedBox(width: 12),
            profilePill,
          ],
        ),
      );
    });
  }
}
