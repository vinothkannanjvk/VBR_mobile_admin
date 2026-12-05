import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../controllers/admin_controller.dart';
import '../../widgets/admin_common_widgets.dart';

class AdminNotificationsScreen extends StatelessWidget {
  final AdminController controller;

  const AdminNotificationsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top row: Create Notification + Mobile Preview
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 800;

              final createCard = AdminCard(
                title: 'Create Notification',
                child: Obx(() {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Title',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFC7D7F0),
                            ),
                          ),
                          Text(
                            '${controller.notifTitleController.text.length} / 80',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: const Color(0xFF7A93B8),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      AdminInputField(
                        controller: controller.notifTitleController,
                        hintText: 'Notification title',
                        onChanged: (_) => controller.update(),
                      ),
                      const SizedBox(height: 14),

                      // Message
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Message',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFC7D7F0),
                            ),
                          ),
                          Text(
                            '${controller.notifMessageController.text.length} / 200',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: const Color(0xFF7A93B8),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      AdminInputField(
                        controller: controller.notifMessageController,
                        hintText: 'Notification message content',
                        maxLines: 3,
                        onChanged: (_) => controller.update(),
                      ),
                      const SizedBox(height: 14),

                      // Audience (Country)
                      Text(
                        'Audience (Country)',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFC7D7F0),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF071430),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF1E3D75), width: 1.1),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: controller.notifAudience.value,
                            dropdownColor: const Color(0xFF0D1E45),
                            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
                            icon: const Icon(Icons.arrow_drop_down, color: AppColors.goldLight),
                            isExpanded: true,
                            items: const [
                              DropdownMenuItem(value: 'All Countries', child: Text('All Countries')),
                              DropdownMenuItem(value: 'Malaysia', child: Text('Malaysia')),
                              DropdownMenuItem(value: 'Singapore', child: Text('Singapore')),
                              DropdownMenuItem(value: 'India', child: Text('India')),
                            ],
                            onChanged: (v) {
                              if (v != null) controller.notifAudience.value = v;
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Timing Radio buttons
                      Wrap(
                        spacing: 14,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          InkWell(
                            onTap: () => controller.isScheduleDelivery.value = false,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Radio<bool>(
                                  value: false,
                                  groupValue: controller.isScheduleDelivery.value,
                                  activeColor: AppColors.goldPrimary,
                                  onChanged: (v) => controller.isScheduleDelivery.value = v!,
                                ),
                                Text(
                                  'Send Now',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: !controller.isScheduleDelivery.value
                                        ? Colors.white
                                        : const Color(0xFF8CA3C7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () => controller.isScheduleDelivery.value = true,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Radio<bool>(
                                  value: true,
                                  groupValue: controller.isScheduleDelivery.value,
                                  activeColor: AppColors.goldPrimary,
                                  onChanged: (v) => controller.isScheduleDelivery.value = v!,
                                ),
                                Text(
                                  'Schedule',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: controller.isScheduleDelivery.value
                                        ? Colors.white
                                        : const Color(0xFF8CA3C7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      if (controller.isScheduleDelivery.value) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF071430),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: const Color(0xFF1E3D75), width: 1),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today, size: 14, color: AppColors.goldLight),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        controller.scheduledDate.value,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(fontSize: 12, color: Colors.white),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF071430),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: const Color(0xFF1E3D75), width: 1),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.access_time, size: 14, color: AppColors.goldLight),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        controller.scheduledTime.value,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(fontSize: 12, color: Colors.white),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 18),

                      // Send Button
                      AdminButton(
                        text: '✈️ Send Notification',
                        onPressed: controller.sendNotification,
                      ),
                    ],
                  );
                }),
              );

              final previewCard = AdminCard(
                title: 'Mobile Notification Preview',
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    // Mockup Phone Screen Frame
                    Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 260),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF040A1A),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFF1B366B), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.6),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Speaker notch
                          Container(
                            width: 60,
                            height: 4,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E386C),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Push Notification Banner Box
                          GetBuilder<AdminController>(
                            builder: (ctrl) {
                              return Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF102148).withOpacity(0.95),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.cyanNeon.withOpacity(0.3), width: 1),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.goldPrimary,
                                            borderRadius: BorderRadius.circular(3),
                                          ),
                                          child: Text(
                                            'VBR',
                                            style: GoogleFonts.rajdhani(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w900,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'now',
                                          style: GoogleFonts.poppins(
                                            fontSize: 9,
                                            color: const Color(0xFF7A93B8),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      ctrl.notifTitleController.text.isNotEmpty
                                          ? ctrl.notifTitleController.text
                                          : "Today's 4D Prediction",
                                      style: GoogleFonts.poppins(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      ctrl.notifMessageController.text.isNotEmpty
                                          ? ctrl.notifMessageController.text
                                          : "Today's focus number is 9087. Check the prediction list now!",
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        color: const Color(0xFFC7D7F0),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 50),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              );

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: createCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 4, child: previewCard),
                  ],
                );
              } else {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    createCard,
                    const SizedBox(height: 16),
                    previewCard,
                  ],
                );
              }
            },
          ),
          const SizedBox(height: 20),

          // Bottom Card: Sent Notifications Table
          AdminCard(
            title: 'Sent Notifications',
            child: Obx(() {
              final list = controller.notificationList;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 700),
                  child: DataTable(
                    headingRowHeight: 40,
                    dataRowMinHeight: 46,
                    dataRowMaxHeight: 52,
                    columnSpacing: 20,
                    horizontalMargin: 8,
                    headingTextStyle: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.goldLight,
                    ),
                    dataTextStyle: GoogleFonts.poppins(
                      fontSize: 12,
                      color: const Color(0xFFC7D7F0),
                    ),
                    columns: const [
                      DataColumn(label: Text('No.')),
                      DataColumn(label: Text('Title')),
                      DataColumn(label: Text('Audience')),
                      DataColumn(label: Text('Scheduled At')),
                      DataColumn(label: Text('Sent At')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Action')),
                    ],
                    rows: list.asMap().entries.map((entry) {
                      final idx = entry.key + 1;
                      final item = entry.value;
                      return DataRow(
                        cells: [
                          DataCell(Text('$idx')),
                          DataCell(Text(item.title)),
                          DataCell(Text(item.audience)),
                          DataCell(Text(item.scheduledAt)),
                          DataCell(Text(item.sentAt)),
                          DataCell(AdminStatusBadge(status: item.status)),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF132B5C),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: const Color(0xFF264C9A), width: 1),
                              ),
                              child: Text(
                                '👁️ View',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
