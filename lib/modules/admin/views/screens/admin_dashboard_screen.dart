import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../controllers/admin_controller.dart';
import '../../widgets/admin_common_widgets.dart';

class AdminDashboardScreen extends StatelessWidget {
  final AdminController controller;

  const AdminDashboardScreen({super.key, required this.controller});

  Future<void> _pickCustomDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: controller.customFilterDate.value ?? DateTime(2026, 11, 25),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.goldPrimary,
              onPrimary: Colors.black,
              surface: Color(0xFF0F234D),
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: const Color(0xFF071430),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      controller.setCustomFilterDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isDashboardError.value && controller.dashboardData.value == null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded, size: 48, color: Color(0xFFFF5252)),
                const SizedBox(height: 12),
                Text(
                  'Failed to load dashboard data',
                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  controller.dashboardErrorMessage.value.isNotEmpty
                      ? controller.dashboardErrorMessage.value
                      : 'An error occurred while connecting to the server.',
                  style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF8CA3C7)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                AdminButton(
                  text: 'Retry',
                  icon: Icons.refresh,
                  onPressed: controller.loadDashboard,
                ),
              ],
            ),
          ),
        );
      }

      final data = controller.dashboardData.value;
      if (data == null) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.goldPrimary),
        );
      }

      final filteredUsers = controller.filteredUserActivities;

      final isMobile = MediaQuery.sizeOf(context).width < 600;
      return SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 12 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top 4 Essential Metric KPI Cards
            LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth > 900;
                final isTablet = constraints.maxWidth > 520 && constraints.maxWidth <= 900;

                final cardWidth = isDesktop
                    ? (constraints.maxWidth - 36) / 4
                    : (isTablet ? (constraints.maxWidth - 12) / 2 : constraints.maxWidth);

                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _buildKpiCard(
                      title: 'Total Registered Users',
                      value: _formatNumber(data.totalRegisteredUsers),
                      subtitle: 'All registered accounts',
                      icon: Icons.people_alt_outlined,
                      iconColor: AppColors.goldLight,
                      width: cardWidth,
                    ),
                    _buildKpiCard(
                      title: "Today's Logged-in Users",
                      value: _formatNumber(data.todayLoggedInUsers),
                      subtitle: 'Active logins today',
                      icon: Icons.how_to_reg_outlined,
                      iconColor: AppColors.cyanNeon,
                      width: cardWidth,
                    ),
                    _buildKpiCard(
                      title: 'Active Users',
                      value: _formatNumber(data.recentActiveUsers),
                      subtitle: 'Active accounts',
                      icon: Icons.bolt_outlined,
                      iconColor: AppColors.goldPrimary,
                      width: cardWidth,
                    ),
                    _buildKpiCard(
                      title: 'New Registrations Today',
                      value: '+${data.newRegistrationsToday}',
                      subtitle: 'Joined today',
                      icon: Icons.person_add_alt_1_outlined,
                      iconColor: AppColors.success,
                      width: cardWidth,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),

            // User Activity Table Card
            AdminCard(
              title: 'Recent User Login Activity',
              trailing: Obx(() {
                final count = controller.filteredUserActivities.length;
                final total = controller.userActivities.length;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF071430),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF1E3D75), width: 1),
                  ),
                  child: Text(
                    'Showing $count of $total Users',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.goldLight,
                    ),
                  ),
                );
              }),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Filter Bar: Search + Date Filter Controls
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 700;

                      final searchWidget = Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFF071430),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF1E3D75), width: 1.1),
                        ),
                        child: TextField(
                          controller: controller.userSearchController,
                          style: GoogleFonts.poppins(fontSize: 12.5, color: Colors.white),
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: 'Search by User ID, Name, Email, or Mobile...',
                            hintStyle: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF7A93B8)),
                            prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.cyanNeon),
                            suffixIcon: Obx(() {
                              if (controller.userSearchQuery.value.isNotEmpty) {
                                return IconButton(
                                  icon: const Icon(Icons.clear, size: 16, color: Color(0xFF8CA3C7)),
                                  onPressed: () => controller.userSearchController.clear(),
                                );
                              }
                              return const SizedBox.shrink();
                            }),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            border: InputBorder.none,
                          ),
                        ),
                      );

                      final dateFilterWidget = Obx(() {
                        return Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _buildDateFilterChip('All', 'All Dates'),
                            _buildDateFilterChip('Today', 'Today'),
                            _buildDateFilterChip('Yesterday', 'Yesterday'),
                            _buildDateFilterChip('Last 7 Days', 'Last 7 Days'),
                            // Calendar Date Picker Button
                            InkWell(
                              onTap: () => _pickCustomDate(context),
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                decoration: BoxDecoration(
                                  color: controller.customFilterDate.value != null
                                      ? AppColors.goldPrimary.withOpacity(0.2)
                                      : const Color(0xFF071430),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: controller.customFilterDate.value != null
                                        ? AppColors.goldLight
                                        : const Color(0xFF1E3D75),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.calendar_month_outlined,
                                      size: 14,
                                      color: controller.customFilterDate.value != null
                                          ? AppColors.goldLight
                                          : const Color(0xFF8CA3C7),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      controller.customFilterDate.value != null
                                          ? _formatDate(controller.customFilterDate.value!)
                                          : 'Pick Date',
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: controller.customFilterDate.value != null
                                            ? AppColors.goldLight
                                            : const Color(0xFFC7D7F0),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Reset Filters Button
                            if (controller.userSearchQuery.value.isNotEmpty ||
                                controller.userDateFilter.value != 'All' ||
                                controller.customFilterDate.value != null) ...[
                              InkWell(
                                onTap: controller.clearUserFilters,
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF381015),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFF6B1D28), width: 1),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.refresh, size: 13, color: Color(0xFFFF5252)),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Reset',
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFFFF5252),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        );
                      });

                      if (isWide) {
                        return Row(
                          children: [
                            Expanded(flex: 5, child: searchWidget),
                            const SizedBox(width: 14),
                            Expanded(flex: 6, child: dateFilterWidget),
                          ],
                        );
                      } else {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            searchWidget,
                            const SizedBox(height: 10),
                            dateFilterWidget,
                          ],
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  // Data Table or Empty State
                  if (controller.userActivities.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: AppColors.goldPrimary.withOpacity(0.12),
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.goldBorder, width: 1.2),
                            ),
                            child: const Icon(Icons.people_outline, size: 30, color: AppColors.goldLight),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No Registered Users Yet',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Real-time user information will automatically appear here when mobile app users register or log in.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF8CA3C7),
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (filteredUsers.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.search_off_rounded, size: 48, color: Color(0xFF5A75A0)),
                          const SizedBox(height: 12),
                          Text(
                            'No matching user activity found',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Try clearing your search query or choosing a different date filter.',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF8CA3C7),
                            ),
                          ),
                          const SizedBox(height: 14),
                          AdminButton(
                            text: 'Reset Filters',
                            isSmall: true,
                            isSecondary: true,
                            onPressed: controller.clearUserFilters,
                          ),
                        ],
                      ),
                    )
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 1050),
                        child: DataTable(
                          headingRowHeight: 40,
                          dataRowMinHeight: 48,
                          dataRowMaxHeight: 56,
                          columnSpacing: 20,
                          horizontalMargin: 12,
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
                            DataColumn(label: SizedBox(width: 80, child: Text('User ID'))),
                            DataColumn(label: SizedBox(width: 140, child: Text('Full Name'))),
                            DataColumn(label: SizedBox(width: 180, child: Text('Email Address'))),
                            DataColumn(label: SizedBox(width: 120, child: Text('Phone Number'))),
                            DataColumn(label: SizedBox(width: 170, child: Text('Registration Date and Time'))),
                            DataColumn(label: SizedBox(width: 170, child: Text('Last Login Date and Time'))),
                            DataColumn(label: SizedBox(width: 110, child: Text('Account Status'))),
                          ],
                          rows: filteredUsers.map((user) {
                            final now = DateTime.now();
                            final isToday = (user.lastLoginTimestamp.year == now.year &&
                                    user.lastLoginTimestamp.month == now.month &&
                                    user.lastLoginTimestamp.day == now.day) ||
                                (user.lastLoginTimestamp.year == 2026 &&
                                    user.lastLoginTimestamp.month == 11 &&
                                    user.lastLoginTimestamp.day == 25);

                            return DataRow(
                              cells: [
                                // 1. User ID
                                DataCell(
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.goldLight.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                        color: AppColors.goldLight.withOpacity(0.35),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      user.userId,
                                      style: GoogleFonts.rajdhani(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                        color: AppColors.goldLight,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ),
                                // 2. Full Name
                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: const LinearGradient(
                                            colors: [Color(0xFF163778), Color(0xFF0F2552)],
                                          ),
                                          border: Border.all(color: AppColors.goldBorder, width: 1),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          _getInitials(user.userName),
                                          style: GoogleFonts.poppins(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.goldLight,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          user.userName,
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                          style: GoogleFonts.poppins(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // 3. Email Address
                                DataCell(
                                  Text(
                                    user.email,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                                // 4. Phone Number
                                DataCell(
                                  Text(
                                    user.mobileNumber,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    style: GoogleFonts.rajdhani(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                      color: const Color(0xFFC7D7F0),
                                    ),
                                  ),
                                ),
                                // 5. Registration Date and Time
                                DataCell(
                                  Text(
                                    user.registrationDate,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11.5,
                                      color: const Color(0xFF8CA3C7),
                                    ),
                                  ),
                                ),
                                // 6. Last Login Date and Time
                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 7,
                                        height: 7,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: isToday ? AppColors.success : const Color(0xFF4A7BD4),
                                          boxShadow: isToday
                                              ? [
                                                  BoxShadow(
                                                    color: AppColors.success.withOpacity(0.6),
                                                    blurRadius: 4,
                                                    spreadRadius: 1,
                                                  ),
                                                ]
                                              : null,
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                      Flexible(
                                        child: Text(
                                          user.lastLoginDateTime,
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                          style: GoogleFonts.rajdhani(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: isToday ? Colors.white : const Color(0xFFBACDE8),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // 7. Account Status
                                DataCell(
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: user.accountStatus.toLowerCase() == 'active'
                                          ? const Color(0xFF0F3E2E)
                                          : const Color(0xFF381015),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: user.accountStatus.toLowerCase() == 'active'
                                            ? AppColors.success
                                            : const Color(0xFFFF5252),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      user.accountStatus,
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: user.accountStatus.toLowerCase() == 'active'
                                            ? AppColors.success
                                            : const Color(0xFFFF5252),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required double width,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F234D), Color(0xFF081432)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1B366B), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF8CA3C7),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: iconColor.withOpacity(0.25), width: 1),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.rajdhani(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              color: const Color(0xFF6B87B0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateFilterChip(String filterKey, String label) {
    return Obx(() {
      final isSelected = controller.userDateFilter.value == filterKey && controller.customFilterDate.value == null;

      return InkWell(
        onTap: () => controller.setUserDateFilter(filterKey),
        borderRadius: BorderRadius.circular(6),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF132D63) : const Color(0xFF071430),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isSelected ? AppColors.goldLight : const Color(0xFF1E3D75),
              width: isSelected ? 1.4 : 1.0,
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? AppColors.goldLight : const Color(0xFFC7D7F0),
            ),
          ),
        ),
      );
    });
  }

  String _formatNumber(int num) {
    if (num >= 1000) {
      final str = num.toString();
      final len = str.length;
      final buffer = StringBuffer();
      for (int i = 0; i < len; i++) {
        if (i > 0 && (len - i) % 3 == 0) {
          buffer.write(',');
        }
        buffer.write(str[i]);
      }
      return buffer.toString();
    }
    return num.toString();
  }

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'U';
  }
}
