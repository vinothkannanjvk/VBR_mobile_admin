import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/routes/admin_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/services/admin_session_service.dart';
import '../controllers/admin_controller.dart';

class AdminSidebar extends StatelessWidget {
  final AdminController controller;

  const AdminSidebar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      decoration: const BoxDecoration(
        color: Color(0xFF040B1E),
        border: Border(
          right: BorderSide(color: Color(0xFF132A54), width: 1.2),
        ),
      ),
      child: Column(
        children: [
          // VBR ADMIN Logo Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFF9C4), Color(0xFFFFD54F), Color(0xFFFF9800)],
                  ).createShader(bounds),
                  child: Text(
                    'VBR',
                    style: GoogleFonts.rajdhani(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      letterSpacing: 1.5,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                CustomPaint(
                  size: const Size(16, 16),
                  painter: _MiniChartPainter(),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.goldPrimary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'ADMIN',
                    style: GoogleFonts.poppins(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Color(0xFF132A54), height: 1),
          const SizedBox(height: 12),

          // Menu navigation items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                _buildMenuItem(
                  tab: AdminTab.dashboard,
                  title: 'Dashboard',
                  icon: Icons.grid_view_rounded,
                ),
                const SizedBox(height: 4),
                _buildMenuItem(
                  tab: AdminTab.predictions,
                  title: 'Prediction Numbers',
                  icon: Icons.analytics_outlined,
                ),
                const SizedBox(height: 4),
                _buildMenuItem(
                  tab: AdminTab.vipNumbers,
                  title: 'VIP Numbers',
                  icon: Icons.workspace_premium_rounded,
                ),
                const SizedBox(height: 4),
                _buildMenuItem(
                  tab: AdminTab.weeklyMonthlyFollow,
                  title: 'Weekly and Monthly Follow Number',
                  icon: Icons.calendar_month_outlined,
                ),
                const SizedBox(height: 4),
                _buildMenuItem(
                  tab: AdminTab.resultsProof,
                  title: 'Results & Proof',
                  icon: Icons.verified_outlined,
                ),
                const SizedBox(height: 4),
                _buildMenuItem(
                  tab: AdminTab.notifications,
                  title: 'Notifications',
                  icon: Icons.notifications_none_rounded,
                ),
                const SizedBox(height: 4),
                _buildMenuItem(
                  tab: AdminTab.appContent,
                  title: 'App Content',
                  icon: Icons.feed_outlined,
                ),
                const SizedBox(height: 4),
                _buildMenuItem(
                  tab: AdminTab.settings,
                  title: 'Settings',
                  icon: Icons.settings_outlined,
                ),
              ],
            ),
          ),

          // Bottom Back to Mobile App / User info
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFF132A54), width: 1),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF132B5C),
                  ),
                  child: const Icon(Icons.person, color: AppColors.goldLight, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Admin User',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'admin@vbr.com',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: const Color(0xFF7A93B8),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.logout_rounded, size: 18, color: Color(0xFFFF5252)),
                  tooltip: 'Logout',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    if (Get.isRegistered<AdminSessionService>()) {
                      Get.find<AdminSessionService>().clearAdminSession();
                    }
                    Get.offAllNamed(AdminRoutes.login);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required AdminTab tab,
    required String title,
    required IconData icon,
  }) {
    return Obx(() {
      final isSelected = controller.currentTab.value == tab;
      return Material(
        color: Colors.transparent,
        child: Builder(
          builder: (itemContext) => InkWell(
            onTap: () {
              controller.switchTab(tab);
              final scaffold = Scaffold.maybeOf(itemContext);
              if (scaffold != null && scaffold.isDrawerOpen) {
                Navigator.of(itemContext).pop();
              }
            },
            borderRadius: BorderRadius.circular(10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.goldPrimary : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.goldPrimary.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : null,
              ),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 18,
                    color: isSelected ? Colors.black : const Color(0xFF8CA3C7),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? Colors.black : const Color(0xFFC7D7F0),
                        height: 1.25,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _MiniChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final barPaint = Paint()
      ..color = const Color(0xFFFFC107)
      ..style = PaintingStyle.fill;

    const barWidth = 3.0;
    const spacing = 1.5;

    // 3 ascending bars
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 9, barWidth, 7),
        const Radius.circular(1),
      ),
      barPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(barWidth + spacing, 5, barWidth, 11),
        const Radius.circular(1),
      ),
      barPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH((barWidth + spacing) * 2, 0, barWidth, 16),
        const Radius.circular(1),
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
