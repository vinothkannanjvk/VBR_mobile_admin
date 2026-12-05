import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../controllers/admin_controller.dart';
import '../../widgets/admin_common_widgets.dart';

class AdminSettingsScreen extends StatelessWidget {
  final AdminController controller;

  const AdminSettingsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Row 1: Admin Profile + Change Password
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 750;

              final profileCard = AdminCard(
                title: 'Admin Profile',
                child: Column(
                  children: [
                    AdminInputField(
                      label: 'Name',
                      controller: controller.adminNameController,
                      hintText: 'Admin name',
                    ),
                    const SizedBox(height: 12),
                    AdminInputField(
                      label: 'Email',
                      controller: controller.adminEmailController,
                      hintText: 'admin@vbr.com',
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ],
                ),
              );

              final passwordCard = AdminCard(
                title: 'Change Password',
                child: Column(
                  children: [
                    AdminInputField(
                      label: 'Current Password',
                      controller: controller.currentPasswordController,
                      hintText: 'Enter current password',
                      obscureText: true,
                      suffix: const Icon(Icons.visibility_off, size: 16, color: Color(0xFF8CA3C7)),
                    ),
                    const SizedBox(height: 10),
                    AdminInputField(
                      label: 'New Password',
                      controller: controller.newPasswordController,
                      hintText: 'Enter new password',
                      obscureText: true,
                      suffix: const Icon(Icons.visibility_off, size: 16, color: Color(0xFF8CA3C7)),
                    ),
                    const SizedBox(height: 10),
                    AdminInputField(
                      label: 'Confirm New Password',
                      controller: controller.confirmPasswordController,
                      hintText: 'Confirm new password',
                      obscureText: true,
                      suffix: const Icon(Icons.visibility_off, size: 16, color: Color(0xFF8CA3C7)),
                    ),
                  ],
                ),
              );

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: profileCard),
                    const SizedBox(width: 16),
                    Expanded(child: passwordCard),
                  ],
                );
              } else {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    profileCard,
                    const SizedBox(height: 16),
                    passwordCard,
                  ],
                );
              }
            },
          ),
          const SizedBox(height: 20),

          // Row 2: App Settings + Admin Access Roles
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 750;

              final appSettingsCard = AdminCard(
                title: 'App Settings',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AdminInputField(
                      label: 'Support Email',
                      controller: controller.supportEmailController,
                      hintText: 'support@vbr.com',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Maintenance Mode',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFC7D7F0),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Temporarily disable mobile app access (e.g. for updates or maintenance)',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        color: const Color(0xFF8CA3C7),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Obx(() {
                      return Row(
                        children: [
                          Switch(
                            value: controller.maintenanceMode.value,
                            activeColor: AppColors.goldPrimary,
                            activeTrackColor: const Color(0xFF3B2E05),
                            inactiveTrackColor: const Color(0xFF162544),
                            inactiveThumbColor: const Color(0xFF5A729A),
                            onChanged: (v) => controller.maintenanceMode.value = v,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              controller.maintenanceMode.value ? 'Enabled (App Offline)' : 'Disabled (App Live)',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: controller.maintenanceMode.value
                                    ? const Color(0xFFFF5252)
                                    : const Color(0xFF00E676),
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              );

              final accessRolesCard = AdminCard(
                title: 'Admin Access Roles',
                child: Obx(() {
                  final roles = controller.adminRoles;
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 420),
                      child: DataTable(
                        headingRowHeight: 38,
                        dataRowMinHeight: 44,
                        dataRowMaxHeight: 48,
                        columnSpacing: 14,
                        horizontalMargin: 4,
                        headingTextStyle: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.goldLight,
                        ),
                        dataTextStyle: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: const Color(0xFFC7D7F0),
                        ),
                        columns: const [
                          DataColumn(label: Text('No.')),
                          DataColumn(label: Text('Role')),
                          DataColumn(label: Text('Description')),
                          DataColumn(label: Text('Status')),
                          DataColumn(label: Text('Action')),
                        ],
                        rows: roles.asMap().entries.map((entry) {
                          final idx = entry.key + 1;
                          final role = entry.value;
                          return DataRow(
                            cells: [
                              DataCell(Text('$idx')),
                              DataCell(Text(role.roleName, style: const TextStyle(fontWeight: FontWeight.w600))),
                              DataCell(
                                SizedBox(
                                  width: 140,
                                  child: Text(
                                    role.description,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              DataCell(
                                Switch(
                                  value: role.isActive,
                                  activeColor: AppColors.goldPrimary,
                                  activeTrackColor: const Color(0xFF3B2E05),
                                  inactiveTrackColor: const Color(0xFF162544),
                                  inactiveThumbColor: const Color(0xFF5A729A),
                                  onChanged: (val) => controller.toggleRoleStatus(role.id, val),
                                ),
                              ),
                              DataCell(
                                InkWell(
                                  onTap: () {},
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF132B5C),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: const Color(0xFF264C9A), width: 1),
                                    ),
                                    child: Text(
                                      '✏️ Edit',
                                      style: GoogleFonts.poppins(fontSize: 10, color: Colors.white),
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
              );

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: appSettingsCard),
                    const SizedBox(width: 16),
                    Expanded(child: accessRolesCard),
                  ],
                );
              } else {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    appSettingsCard,
                    const SizedBox(height: 16),
                    accessRolesCard,
                  ],
                );
              }
            },
          ),
          const SizedBox(height: 24),

          // Bottom Action: Save Settings
          Center(
            child: SizedBox(
              width: 220,
              child: AdminButton(
                text: '💾 Save Settings',
                onPressed: controller.saveSettings,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
