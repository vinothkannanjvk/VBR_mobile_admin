import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_banner_ad_widget.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/background_scaffold.dart';
import '../controllers/notifications_controller.dart';

class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      bottomNavigationBar: const SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBannerAdWidget(
              margin: EdgeInsets.only(bottom: 4),
            ),
          ],
        ),
      ),
      appBar: const AppTopBar(
        title: 'Notifications',
        showBackButton: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.goldLight,
          backgroundColor: const Color(0xFF071430),
          onRefresh: controller.refreshNotifications,
          child: Obx(() {
            if (controller.isLoading.value && controller.notifications.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.goldLight,
                ),
              );
            }

            if (controller.errorMessage.value != null && controller.notifications.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline_rounded, size: 48, color: Color(0xFFE57373)),
                      const SizedBox(height: 12),
                      Text(
                        controller.errorMessage.value!,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFFC7D7F0)),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: controller.loadNotifications,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.goldPrimary,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text('Retry', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (controller.notifications.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.25),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF071430),
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFF1E3A70), width: 1.5),
                            ),
                            child: const Icon(
                              Icons.notifications_off_outlined,
                              size: 42,
                              color: AppColors.goldLight,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No notifications yet',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'We will notify you when new predictions, VIP alerts, or updates arrive.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF8CA3C7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }

            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              itemCount: controller.notifications.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12, top: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Updates',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white70,
                              ),
                            ),
                            if (controller.unreadCount > 0) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.goldPrimary,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${controller.unreadCount} new',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (controller.unreadCount > 0)
                          GestureDetector(
                            onTap: controller.markAllAsRead,
                            child: Text(
                              'Mark all as read',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.goldLight,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                }

                final item = controller.notifications[index - 1];
                return InkWell(
                  onTap: () => controller.markAsRead(item.id),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: item.isRead
                            ? const [Color(0xFF0B1938), Color(0xFF061024)]
                            : const [Color(0xFF0F2656), Color(0xFF0A1838)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: item.isRead
                            ? const Color(0xFF183160)
                            : AppColors.cyanNeon.withOpacity(0.6),
                        width: item.isRead ? 1.0 : 1.3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.35),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF071126),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: item.iconColor.withOpacity(0.6),
                              width: 1.2,
                            ),
                          ),
                          child: Icon(
                            item.icon,
                            size: 20,
                            color: item.iconColor,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: item.isRead ? FontWeight.w600 : FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  if (!item.isRead) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.cyanNeon.withOpacity(0.18),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: AppColors.cyanNeon, width: 0.8),
                                      ),
                                      child: Text(
                                        'NEW',
                                        style: GoogleFonts.poppins(
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.cyanNeon,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item.subtitle,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: const Color(0xFF8CA3C7),
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    item.date.isNotEmpty && item.date != item.time
                                        ? '${item.date} • ${item.time}'
                                        : item.time,
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      color: AppColors.goldLight.withOpacity(0.85),
                                    ),
                                  ),
                                  Text(
                                    item.isRead ? 'Read' : 'Unread',
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      color: item.isRead
                                          ? const Color(0xFF6A84A9)
                                          : AppColors.cyanNeon,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }),
        ),
      ),
    );
  }
}
