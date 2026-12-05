import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/theme/app_colors.dart';
import '../controllers/admin_controller.dart';
import '../widgets/admin_header.dart';
import '../widgets/admin_sidebar.dart';
import 'screens/admin_content_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/admin_notifications_screen.dart';
import 'screens/admin_predictions_screen.dart';
import 'screens/admin_results_proof_screen.dart';
import 'screens/admin_settings_screen.dart';
import 'screens/admin_vip_screen.dart';
import 'screens/admin_weekly_monthly_follow_screen.dart';

class AdminPanelView extends GetView<AdminController> {
  const AdminPanelView({super.key});

  Widget _buildCurrentScreen(AdminTab tab) {
    switch (tab) {
      case AdminTab.dashboard:
        return AdminDashboardScreen(controller: controller);
      case AdminTab.predictions:
        return AdminPredictionsScreen(controller: controller);
      case AdminTab.vipNumbers:
        return AdminVipScreen(controller: controller);
      case AdminTab.weeklyMonthlyFollow:
        return AdminWeeklyMonthlyFollowScreen(controller: controller);
      case AdminTab.resultsProof:
        return AdminResultsProofScreen(controller: controller);
      case AdminTab.notifications:
        return AdminNotificationsScreen(controller: controller);
      case AdminTab.appContent:
        return AdminContentScreen(controller: controller);
      case AdminTab.settings:
        return AdminSettingsScreen(controller: controller);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 850;

        if (isDesktop) {
          // Desktop / Tablet Landscape Layout with fixed Sidebar
          return Scaffold(
            backgroundColor: AppColors.bgDarkTop,
            body: Container(
              decoration: const BoxDecoration(
                gradient: AppColors.backgroundGradient,
              ),
              child: Row(
                children: [
                  AdminSidebar(controller: controller),
                  Expanded(
                    child: Column(
                      children: [
                        AdminHeader(controller: controller),
                        Expanded(
                          child: Obx(() => _buildCurrentScreen(controller.currentTab.value)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        } else {
          // Mobile / Tablet Portrait Layout with Drawer
          return Scaffold(
            backgroundColor: AppColors.bgDarkTop,
            drawer: Drawer(
              backgroundColor: const Color(0xFF040B1E),
              child: SafeArea(
                child: AdminSidebar(controller: controller),
              ),
            ),
            body: Container(
              decoration: const BoxDecoration(
                gradient: AppColors.backgroundGradient,
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    Builder(
                      builder: (innerContext) {
                        return AdminHeader(
                          controller: controller,
                          leadingActions: IconButton(
                            icon: const Icon(Icons.menu_rounded, color: AppColors.goldLight),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                            onPressed: () => Scaffold.of(innerContext).openDrawer(),
                          ),
                        );
                      },
                    ),
                    Expanded(
                      child: Obx(() => _buildCurrentScreen(controller.currentTab.value)),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
      },
    );
  }
}
