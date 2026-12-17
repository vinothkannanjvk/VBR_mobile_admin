import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/country_flag.dart';
import '../../controllers/admin_controller.dart';
import '../../widgets/admin_common_widgets.dart';

class AdminVipScreen extends StatelessWidget {
  final AdminController controller;

  const AdminVipScreen({super.key, required this.controller});

  void _showEditVipDateDialog(BuildContext context) {
    final textController = TextEditingController(text: controller.vipDate.value);
    Get.defaultDialog(
      title: 'Edit VIP Date',
      titleStyle: GoogleFonts.poppins(color: AppColors.goldText, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: const Color(0xFF0D1E45),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Enter the VIP draw date string (e.g. 03 Dec 2026):',
            style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFFC7D7F0)),
          ),
          const SizedBox(height: 10),
          AdminInputField(
            controller: textController,
            hintText: 'e.g. 03 Dec 2026',
            prefixIcon: Icons.calendar_today_rounded,
          ),
        ],
      ),
      textConfirm: 'Save',
      textCancel: 'Cancel',
      confirmTextColor: Colors.black,
      buttonColor: AppColors.goldPrimary,
      cancelTextColor: const Color(0xFFC7D7F0),
      onConfirm: () {
        final val = textController.text.trim();
        if (val.isNotEmpty) {
          controller.setVipDate(val);
          Get.back();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Card 1: Add / Edit VIP Numbers
          AdminCard(
            title: 'Add / Edit VIP Numbers',
            trailing: Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF142B5B),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.goldBorder, width: 1.0),
                  ),
                  child: Text(
                    'Today Focus Number',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.goldLight,
                    ),
                  ),
                ),
                Obx(
                  () => AdminStatusBadge(status: controller.vipStatus.value),
                ),
              ],
            ),
            child: Obx(() {
              final isMalaysia = controller.selectedVipCountry.value == 'Malaysia';
              final isSingapore = controller.selectedVipCountry.value == 'Singapore';
              final isIndia = controller.selectedVipCountry.value == 'India';

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Country Selector Chips
                  Row(
                    children: [
                      Text(
                        'Country',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFC7D7F0),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            AdminCountryChip(
                              label: 'Malaysia',
                              countryType: CountryType.malaysia,
                              isSelected: isMalaysia,
                              onTap: () => controller.setVipCountry('Malaysia'),
                            ),
                            AdminCountryChip(
                              label: 'Singapore',
                              countryType: CountryType.singapore,
                              isSelected: isSingapore,
                              onTap: () => controller.setVipCountry('Singapore'),
                            ),
                            AdminCountryChip(
                              label: 'India',
                              countryType: CountryType.india,
                              isSelected: isIndia,
                              onTap: () => controller.setVipCountry('India'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // 2. Malaysia 3 Segments Selector (Only when Malaysia is selected)
                  if (isMalaysia) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF071430),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF1B366B), width: 1.1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.layers_outlined, size: 16, color: AppColors.cyanNeon),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Malaysia Segments (3 Mobile App Segments)',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Select a Malaysia segment to manage its VIP Today Focus number.',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: const Color(0xFF8CA3C7),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildSegmentChip(
                                id: 'mpt',
                                title: 'Magnum, Da Ma Cai, Sports Toto, MPT',
                                shortLabel: 'Segment 1 • MPT / Magnum / Toto',
                                isSelected: controller.selectedVipMalaysiaSegment.value == 'mpt',
                                onTap: () => controller.setVipMalaysiaSegment('mpt'),
                              ),
                              _buildSegmentChip(
                                id: 'daily_draw',
                                title: 'Daily Draw Grand Dragon / 9 Lotto',
                                shortLabel: 'Segment 2 • Grand Dragon / 9 Lotto',
                                isSelected: controller.selectedVipMalaysiaSegment.value == 'daily_draw',
                                onTap: () => controller.setVipMalaysiaSegment('daily_draw'),
                              ),
                              _buildSegmentChip(
                                id: 'east_malaysia',
                                title: 'Sabah 88, Sarawak, Sandakan',
                                shortLabel: 'Segment 3 • Sabah 88 / Sarawak / Sandakan',
                                isSelected: controller.selectedVipMalaysiaSegment.value == 'east_malaysia',
                                onTap: () => controller.setVipMalaysiaSegment('east_malaysia'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],

                  // 3. Active Segment Info Bar
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0C1B3A),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF1E3D75), width: 1.1),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final stackInfo = constraints.maxWidth < 520;
                        final titleColumn = Row(
                          children: [
                            const Icon(
                              Icons.verified_outlined,
                              color: AppColors.goldPrimary,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    controller.selectedVipProvider.value,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.goldLight,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'VIP Number Watch • Live mobile app focus target',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: const Color(0xFF8CA3C7),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                        final focusTag = Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF142B5B),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.cyanNeon, width: 0.8),
                          ),
                          child: Text(
                            controller.currentVipFocusLabel,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.cyanNeon,
                            ),
                          ),
                        );
                        final datePill = InkWell(
                          onTap: () => _showEditVipDateDialog(context),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF071430),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.goldBorder.withOpacity(0.8), width: 1.0),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.calendar_month_rounded, size: 13, color: AppColors.goldLight),
                                const SizedBox(width: 6),
                                Text(
                                  controller.vipDate.value.isNotEmpty ? controller.vipDate.value : 'Set Date',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.goldLight,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.edit_outlined, size: 11, color: AppColors.cyanNeon),
                              ],
                            ),
                          ),
                        );

                        if (stackInfo) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              titleColumn,
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [focusTag, datePill],
                              ),
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: titleColumn),
                            const SizedBox(width: 10),
                            focusTag,
                            const SizedBox(width: 10),
                            datePill,
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 4. VIP Today Focus Number Box / India VIP 4 Categories
                  if (isIndia)
                    _buildIndiaVipCard(context, controller)
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF0E1E42), Color(0xFF08132A)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.goldBorder,
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.goldPrimary.withOpacity(0.2),
                            blurRadius: 14,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.goldGradient,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Text(
                                      'Today Focus Number',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Flexible(
                                    child: Text(
                                      controller.currentVipFocusLabel,
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF142B5B),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: AppColors.goldLight, width: 0.8),
                                ),
                                child: Text(
                                  'Editable Field',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.goldLight,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Enter the exclusive Today Focus number for ${controller.selectedVipProvider.value}. This number is displayed directly on the mobile app\'s VIP Number Watch screen.',
                            style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              color: const Color(0xFF8CA3C7),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Editable Text Field for Today Focus
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final stackInput = constraints.maxWidth < 460;
                              final focusBox = Container(
                                width: stackInput ? double.infinity : 200,
                                height: 56,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF071228),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppColors.goldBorder, width: 1.8),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.goldPrimary.withOpacity(0.25),
                                      blurRadius: 12,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: TextFormField(
                                    controller: controller.vipTodayFocusController,
                                    textAlign: TextAlign.center,
                                    keyboardType: TextInputType.text,
                                    style: GoogleFonts.rajdhani(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.goldLight,
                                      letterSpacing: 4,
                                    ),
                                    decoration: const InputDecoration(
                                      isDense: true,
                                      contentPadding: EdgeInsets.zero,
                                      border: InputBorder.none,
                                      hintText: 'Focus',
                                      hintStyle: TextStyle(
                                        color: Color(0xFF4A6590),
                                        fontSize: 16,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                              final helperText = Text(
                                'Tap and enter any number with digits 0-9 or * (e.g. 7, 753*, 1234*, 0025). Changes update live in the mobile app upon clicking "Publish VIP".',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: const Color(0xFFC7D7F0),
                                ),
                              );

                              if (stackInput) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    focusBox,
                                    const SizedBox(height: 12),
                                    helperText,
                                  ],
                                );
                              }
                              return Row(
                                children: [
                                  focusBox,
                                  const SizedBox(width: 16),
                                  Expanded(child: helperText),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),

                  // 5. Bottom Controls: Draft/Published & Action Buttons
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: 12,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Text(
                            'Draft / Published: ',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF8CA3C7),
                            ),
                          ),
                          InkWell(
                            onTap: () => controller.vipStatus.value = 'Draft',
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Radio<String>(
                                  value: 'Draft',
                                  groupValue: controller.vipStatus.value,
                                  activeColor: AppColors.goldPrimary,
                                  onChanged: (v) => controller.vipStatus.value = v!,
                                ),
                                Text(
                                  'Draft',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: controller.vipStatus.value == 'Draft'
                                        ? Colors.white
                                        : const Color(0xFF8CA3C7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () => controller.vipStatus.value = 'Published',
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Radio<String>(
                                  value: 'Published',
                                  groupValue: controller.vipStatus.value,
                                  activeColor: AppColors.goldPrimary,
                                  onChanged: (v) => controller.vipStatus.value = v!,
                                ),
                                Text(
                                  'Published',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: controller.vipStatus.value == 'Published'
                                        ? Colors.white
                                        : const Color(0xFF8CA3C7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          AdminButton(
                            text: '💾 Save Draft',
                            isSecondary: true,
                            onPressed: controller.saveVipDraft,
                          ),
                          AdminButton(
                            text: '🚀 Publish VIP',
                            onPressed: controller.publishVip,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 20),

          // Card 2: Recent VIP Updates Table
          AdminCard(
            title: 'Recent VIP Updates',
            child: Obx(() {
              final list = controller.vipList;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 720),
                  child: DataTable(
                    headingRowHeight: 40,
                    dataRowMinHeight: 46,
                    dataRowMaxHeight: 52,
                    columnSpacing: 18,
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
                      DataColumn(label: Text('Country')),
                      DataColumn(label: Text('Provider')),
                      DataColumn(label: Text('Today Focus')),
                      DataColumn(label: Text('Date')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Action')),
                    ],
                    rows: list.asMap().entries.map((entry) {
                      final idx = entry.key + 1;
                      final item = entry.value;
                      return DataRow(
                        cells: [
                          DataCell(Text('$idx')),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CountryFlagBadge(
                                  country: item.countryType,
                                  size: 16,
                                  hasBorder: false,
                                ),
                                const SizedBox(width: 6),
                                Text(item.country),
                              ],
                            ),
                          ),
                          DataCell(Text(item.provider)),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF091738),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: AppColors.goldBorder, width: 1.0),
                              ),
                              child: Text(
                                item.focusDisplay,
                                style: GoogleFonts.rajdhani(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                  color: AppColors.goldLight,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                          ),
                          DataCell(Text(item.date)),
                          DataCell(AdminStatusBadge(status: item.status)),
                          DataCell(
                            InkWell(
                              onTap: () => controller.editVipItem(item),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF132B5C),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: const Color(0xFF264C9A), width: 1),
                                ),
                                child: Text(
                                  '✏️ Edit',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: Colors.white,
                                  ),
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

  Widget _buildSegmentChip({
    required String id,
    required String title,
    required String shortLabel,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF13326B) : const Color(0xFF091738),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.goldLight : const Color(0xFF1D3B73),
            width: isSelected ? 1.6 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.goldPrimary.withOpacity(0.2),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 14,
              color: isSelected ? AppColors.goldPrimary : const Color(0xFF5A75A0),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                shortLabel,
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : const Color(0xFF8CA3C7),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIndiaVipCard(BuildContext context, AdminController controller) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0E1E42), Color(0xFF08132A)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.goldBorder,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.goldPrimary.withOpacity(0.2),
            blurRadius: 14,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Top row: Title and ★ VIP badge
          Stack(
            alignment: Alignment.center,
            children: [
              Center(
                child: Text(
                  'Dear and Kerala',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    gradient: AppColors.goldGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: Colors.black,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'VIP',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // "All show match" pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
            decoration: BoxDecoration(
              gradient: AppColors.goldGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'All show match',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Colors.black,
              ),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Special Formula Predictions (India)',
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              color: const Color(0xFF8CA3C7),
            ),
          ),

          const SizedBox(height: 18),

          // 2x2 Grid of Editable Input Fields for the 4 Categories
          Row(
            children: [
              Expanded(
                child: _buildIndiaGridInputBox(
                  title: 'All Board',
                  hintText: 'e.g. 0',
                  controller: controller.indiaVipAllBoardController,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _buildIndiaGridInputBox(
                  title: 'ABC',
                  hintText: 'e.g. 140',
                  controller: controller.indiaVipAbcController,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildIndiaGridInputBox(
                  title: 'AB / AC / BC',
                  hintText: 'e.g. 10, 14, 40',
                  controller: controller.indiaVipAbAcBcController,
                  isPairField: true,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _buildIndiaGridInputBox(
                  title: '4D',
                  hintText: 'e.g. 3140',
                  controller: controller.indiaVip4DController,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 14, color: AppColors.cyanNeon),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'All 4 categories are editable text fields matching the India VIP screen. Tap on any box to edit. Changes update live in the mobile app upon clicking "Publish VIP".',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFFC7D7F0),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndiaGridInputBox({
    required String title,
    required String hintText,
    required TextEditingController controller,
    bool isPairField = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF071430),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.goldBorder,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.text,
            style: isPairField
                ? GoogleFonts.rajdhani(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppColors.goldLight,
                    letterSpacing: 2,
                  )
                : GoogleFonts.rajdhani(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: AppColors.goldLight,
                    letterSpacing: 3,
                  ),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 4),
              border: InputBorder.none,
              hintText: hintText,
              hintStyle: const TextStyle(
                color: Color(0xFF4A6590),
                fontSize: 14,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
