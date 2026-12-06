import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/country_flag.dart';
import '../../controllers/admin_controller.dart';
import '../../widgets/admin_common_widgets.dart';

class AdminPredictionsScreen extends StatelessWidget {
  final AdminController controller;

  const AdminPredictionsScreen({super.key, required this.controller});

  void _showAddBaseNumberDialog(BuildContext context) {
    final textController = TextEditingController();
    Get.defaultDialog(
      title: 'Add Prediction Number',
      titleStyle: GoogleFonts.poppins(color: AppColors.goldText, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: const Color(0xFF0D1E45),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Enter a prediction number for ${controller.currentPredictionSegmentTitle}:',
            style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFFC7D7F0)),
          ),
          const SizedBox(height: 10),
          AdminInputField(
            controller: textController,
            hintText: 'e.g. 7820, 7535*, 007',
            keyboardType: TextInputType.text,
            prefixIcon: Icons.tag,
          ),
        ],
      ),
      textConfirm: 'Add',
      textCancel: 'Cancel',
      confirmTextColor: Colors.black,
      buttonColor: AppColors.goldPrimary,
      cancelTextColor: const Color(0xFFC7D7F0),
      onConfirm: () {
        final val = textController.text.trim();
        final success = controller.addPredictionNumber(val);
        if (success) {
          textController.clear();
          Get.back();
        }
      },
    );
  }

  void _showEditBaseNumberDialog(BuildContext context, int index, String initialValue) {
    final textController = TextEditingController(text: initialValue);
    Get.defaultDialog(
      title: 'Edit Prediction Number',
      titleStyle: GoogleFonts.poppins(color: AppColors.goldText, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: const Color(0xFF0D1E45),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Modify the prediction number:',
            style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFFC7D7F0)),
          ),
          const SizedBox(height: 10),
          AdminInputField(
            controller: textController,
            hintText: 'e.g. 7820, 7535*, 007',
            keyboardType: TextInputType.text,
            prefixIcon: Icons.edit_note,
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
        final success = controller.editPredictionNumber(index, val);
        if (success) {
          Get.back();
        }
      },
    );
  }

  void _showAdd3DNumberDialog(BuildContext context) {
    final textController = TextEditingController();
    Get.defaultDialog(
      title: 'Add 3D Number',
      titleStyle: GoogleFonts.poppins(color: AppColors.goldText, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: const Color(0xFF0D1E45),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Enter a 3D prediction number for ${controller.currentPredictionSegmentTitle}:',
            style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFFC7D7F0)),
          ),
          const SizedBox(height: 10),
          AdminInputField(
            controller: textController,
            hintText: 'e.g. 753, 753*, 007',
            keyboardType: TextInputType.text,
            prefixIcon: Icons.tag,
          ),
        ],
      ),
      textConfirm: 'Add',
      textCancel: 'Cancel',
      confirmTextColor: Colors.black,
      buttonColor: AppColors.goldPrimary,
      cancelTextColor: const Color(0xFFC7D7F0),
      onConfirm: () {
        final val = textController.text.trim();
        final success = controller.add3DNumber(val);
        if (success) {
          textController.clear();
          Get.back();
        }
      },
    );
  }

  void _showEdit3DNumberDialog(BuildContext context, int index, String initialValue) {
    final textController = TextEditingController(text: initialValue);
    Get.defaultDialog(
      title: 'Edit 3D Number',
      titleStyle: GoogleFonts.poppins(color: AppColors.goldText, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: const Color(0xFF0D1E45),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Modify the 3D prediction number:',
            style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFFC7D7F0)),
          ),
          const SizedBox(height: 10),
          AdminInputField(
            controller: textController,
            hintText: 'e.g. 753, 753*, 007',
            keyboardType: TextInputType.text,
            prefixIcon: Icons.edit_note,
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
        final success = controller.edit3DNumber(index, val);
        if (success) {
          Get.back();
        }
      },
    );
  }

  void _showAddAbcDialog(BuildContext context) {
    final textController = TextEditingController();
    Get.defaultDialog(
      title: 'Add ABC Number (3D)',
      titleStyle: GoogleFonts.poppins(color: AppColors.goldText, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: const Color(0xFF0D1E45),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Enter an ABC number for Kerala Dear:',
            style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFFC7D7F0)),
          ),
          const SizedBox(height: 10),
          AdminInputField(
            controller: textController,
            hintText: 'e.g. 192, 192*, 007',
            keyboardType: TextInputType.text,
          ),
        ],
      ),
      textConfirm: 'Add',
      textCancel: 'Cancel',
      confirmTextColor: Colors.black,
      buttonColor: AppColors.goldPrimary,
      cancelTextColor: const Color(0xFFC7D7F0),
      onConfirm: () {
        final val = textController.text.trim();
        final success = controller.addAbcNumber(val);
        if (success) {
          textController.clear();
          Get.back();
        }
      },
    );
  }

  void _showEditAbcDialog(BuildContext context, int index, String initialValue) {
    final textController = TextEditingController(text: initialValue);
    Get.defaultDialog(
      title: 'Edit ABC Number',
      titleStyle: GoogleFonts.poppins(color: AppColors.goldText, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: const Color(0xFF0D1E45),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      content: AdminInputField(
        controller: textController,
        hintText: 'e.g. 192, 192*, 007',
        keyboardType: TextInputType.text,
      ),
      textConfirm: 'Save',
      textCancel: 'Cancel',
      confirmTextColor: Colors.black,
      buttonColor: AppColors.goldPrimary,
      cancelTextColor: const Color(0xFFC7D7F0),
      onConfirm: () {
        final val = textController.text.trim();
        final success = controller.editAbcNumber(index, val);
        if (success) {
          Get.back();
        }
      },
    );
  }

  void _showAdd4DDialog(BuildContext context) {
    final textController = TextEditingController();
    Get.defaultDialog(
      title: 'Add 4D Number',
      titleStyle: GoogleFonts.poppins(color: AppColors.goldText, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: const Color(0xFF0D1E45),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Enter a 4D number for Kerala Dear:',
            style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFFC7D7F0)),
          ),
          const SizedBox(height: 10),
          AdminInputField(
            controller: textController,
            hintText: 'e.g. 5192, 5192*, 0025',
            keyboardType: TextInputType.text,
          ),
        ],
      ),
      textConfirm: 'Add',
      textCancel: 'Cancel',
      confirmTextColor: Colors.black,
      buttonColor: AppColors.goldPrimary,
      cancelTextColor: const Color(0xFFC7D7F0),
      onConfirm: () {
        final val = textController.text.trim();
        final success = controller.add4DNumber(val);
        if (success) {
          textController.clear();
          Get.back();
        }
      },
    );
  }

  void _showEdit4DDialog(BuildContext context, int index, String initialValue) {
    final textController = TextEditingController(text: initialValue);
    Get.defaultDialog(
      title: 'Edit 4D Number',
      titleStyle: GoogleFonts.poppins(color: AppColors.goldText, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: const Color(0xFF0D1E45),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      content: AdminInputField(
        controller: textController,
        hintText: 'e.g. 5192, 5192*, 0025',
        keyboardType: TextInputType.text,
      ),
      textConfirm: 'Save',
      textCancel: 'Cancel',
      confirmTextColor: Colors.black,
      buttonColor: AppColors.goldPrimary,
      cancelTextColor: const Color(0xFFC7D7F0),
      onConfirm: () {
        final val = textController.text.trim();
        final success = controller.edit4DNumber(index, val);
        if (success) {
          Get.back();
        }
      },
    );
  }

  void _showEditDateDialog(BuildContext context) {
    final textController = TextEditingController(text: controller.predictionDate.value);
    Get.defaultDialog(
      title: 'Edit Draw Date',
      titleStyle: GoogleFonts.poppins(color: AppColors.goldText, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: const Color(0xFF0D1E45),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Enter the draw date string (e.g. 03 Dec 2026):',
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
          controller.setPredictionDate(val);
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
          AdminCard(
            title: 'Manage Prediction Numbers',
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
                    '3D & 4D Base Numbers',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.goldLight,
                    ),
                  ),
                ),
                Obx(
                  () => AdminStatusBadge(status: controller.predictionStatus.value),
                ),
              ],
            ),
            child: Obx(() {
              final isMalaysia = controller.selectedPredictionCountry.value == 'Malaysia';
              final isSingapore = controller.selectedPredictionCountry.value == 'Singapore';
              final isIndia = controller.selectedPredictionCountry.value == 'India';

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Country Selector
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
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
                              onTap: () => controller.onPredictionCountryChanged('Malaysia'),
                            ),
                            AdminCountryChip(
                              label: 'Singapore',
                              countryType: CountryType.singapore,
                              isSelected: isSingapore,
                              onTap: () => controller.onPredictionCountryChanged('Singapore'),
                            ),
                            AdminCountryChip(
                              label: 'India',
                              countryType: CountryType.india,
                              isSelected: isIndia,
                              onTap: () => controller.onPredictionCountryChanged('India'),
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
                            'Select a Malaysia segment to manage its independent 3D and 4D Base numbers matching the mobile app.',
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
                                isSelected: controller.selectedMalaysiaSegment.value == 'mpt',
                                onTap: () => controller.onMalaysiaSegmentChanged('mpt'),
                              ),
                              _buildSegmentChip(
                                id: 'daily_draw',
                                title: 'Daily Draw Grand Dragon / 9 Lotto',
                                shortLabel: 'Segment 2 • Grand Dragon / 9 Lotto',
                                isSelected: controller.selectedMalaysiaSegment.value == 'daily_draw',
                                onTap: () => controller.onMalaysiaSegmentChanged('daily_draw'),
                              ),
                              _buildSegmentChip(
                                id: 'east_malaysia',
                                title: 'Sabah 88, Sarawak, Sandakan',
                                shortLabel: 'Segment 3 • Sabah 88 / Sarawak / Sandakan',
                                isSelected: controller.selectedMalaysiaSegment.value == 'east_malaysia',
                                onTap: () => controller.onMalaysiaSegmentChanged('east_malaysia'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],

                  // 3. Active Segment Banner / Header (Mirrors media screenshot)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 14, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0F2552), Color(0xFF081432)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF204585), width: 1.0),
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
                                    controller.currentPredictionSegmentTitle,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.goldLight,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    isIndia
                                        ? 'India Lottery Guessing • Category: ABC, 4D, All Board, AB/AC/BC'
                                        : '3D and 4D Base Numbers • Mobile App Section',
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
                            controller.currentPredictionFocusLabel,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.cyanNeon,
                            ),
                          ),
                        );
                        final datePill = InkWell(
                          onTap: () => _showEditDateDialog(context),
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
                                  controller.predictionDate.value,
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

                  // 4. Malaysia and Singapore: 3D and 4D Base Numbers Layout Matching Mobile App
                  if (!isIndia) ...[
                    // SECTION A: 3D Prediction Numbers (Mirrors Mobile App's 3D Card)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF07132B),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF1C3668), width: 1.2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Mobile App 3D Badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.goldGradient,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '3D',
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Flexible(
                                    child: Text(
                                      '3D Prediction Numbers',
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '${controller.prediction3DNumbers.length} Numbers',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: const Color(0xFF8CA3C7),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Manage 3D prediction numbers for this segment. Tap ✏️ to edit or ✕ to remove.',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: const Color(0xFF8CA3C7),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Wrap of 3D number pills
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              ...controller.prediction3DNumbers.asMap().entries.map((entry) {
                                final idx = entry.key;
                                final numStr = entry.value;
                                return _buildNumberPill(
                                  numStr: numStr,
                                  onEdit: () => _showEdit3DNumberDialog(context, idx, numStr),
                                  onDelete: () => controller.remove3DNumber(idx),
                                );
                              }),
                            ],
                          ),
                          const SizedBox(height: 12),
                          AdminButton(
                            text: '+ Add 3D Number',
                            isSecondary: true,
                            width: double.infinity,
                            onPressed: () => _showAdd3DNumberDialog(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // SECTION B: Base Prediction Numbers (4D Base Number - Mirrors Mobile App Card)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF07132B),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF1C3668), width: 1.2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Mobile App 4D Base Badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.goldGradient,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      isSingapore ? '4D Base Numbers' : '4D Base Number',
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Flexible(
                                    child: Text(
                                      'Base Prediction Numbers',
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '${controller.predictionBaseNumbers.length} Numbers',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: const Color(0xFF8CA3C7),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Manage 4D base numbers matching the mobile app. Tap ✏️ to edit or ✕ to remove.',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: const Color(0xFF8CA3C7),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // 4D Numbers Pills
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              ...controller.predictionBaseNumbers.asMap().entries.map((entry) {
                                final idx = entry.key;
                                final numStr = entry.value;
                                return _buildNumberPill(
                                  numStr: numStr,
                                  onEdit: () => _showEditBaseNumberDialog(context, idx, numStr),
                                  onDelete: () => controller.removePredictionNumber(idx),
                                );
                              }),
                            ],
                          ),
                          const SizedBox(height: 12),
                          AdminButton(
                            text: '+ Add Number',
                            isSecondary: true,
                            width: double.infinity,
                            onPressed: () => _showAddBaseNumberDialog(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ] else ...[
                    // 5. India: Dear and Kerala Layout Matching Mobile App
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF07132B),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF1C3668), width: 1.2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 10,
                            runSpacing: 6,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.goldGradient,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'ABC',
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'ABC',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '${controller.predictionAbcNumbers.length} Numbers',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: const Color(0xFF8CA3C7),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '3-digit guessing numbers matching mobile app ABC section. Tap ✏️ to edit or ✕ to remove.',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: const Color(0xFF8CA3C7),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              ...controller.predictionAbcNumbers.asMap().entries.map((entry) {
                                final idx = entry.key;
                                final numStr = entry.value;
                                return _buildNumberPill(
                                  numStr: numStr,
                                  onEdit: () => _showEditAbcDialog(context, idx, numStr),
                                  onDelete: () => controller.removeAbcNumber(idx),
                                );
                              }),
                            ],
                          ),
                          const SizedBox(height: 12),
                          AdminButton(
                            text: '+ Add ABC Number',
                            isSecondary: true,
                            width: double.infinity,
                            onPressed: () => _showAddAbcDialog(context),
                          ),
                          const SizedBox(height: 18),

                          // 4D Section
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 10,
                            runSpacing: 6,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.goldGradient,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '4D',
                                      style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    '4D',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '${controller.prediction4DNumbers.length} Numbers',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: const Color(0xFF8CA3C7),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '4-digit prediction numbers matching mobile app 4D section.',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: const Color(0xFF8CA3C7),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              ...controller.prediction4DNumbers.asMap().entries.map((entry) {
                                final idx = entry.key;
                                final numStr = entry.value;
                                return _buildNumberPill(
                                  numStr: numStr,
                                  onEdit: () => _showEdit4DDialog(context, idx, numStr),
                                  onDelete: () => controller.remove4DNumber(idx),
                                );
                              }),
                            ],
                          ),
                          const SizedBox(height: 12),
                          AdminButton(
                            text: '+ Add 4D Number',
                            isSecondary: true,
                            width: double.infinity,
                            onPressed: () => _showAdd4DDialog(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // 6. Actions (Save Draft & Update & Publish)
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      AdminButton(
                        text: '💾 Save Draft',
                        isSecondary: true,
                        onPressed: () => controller.savePredictionDraft(),
                      ),
                      AdminButton(
                        text: '🚀 Update & Publish Predictions',
                        onPressed: () => controller.publishPredictions(),
                      ),
                    ],
                  ),
                ],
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

  Widget _buildNumberPill({
    required String numStr,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF091738),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF1E3D75), width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            numStr,
            style: GoogleFonts.rajdhani(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.goldLight,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: onEdit,
            borderRadius: BorderRadius.circular(4),
            child: const Padding(
              padding: EdgeInsets.all(2.0),
              child: Icon(Icons.edit_outlined, size: 14, color: AppColors.cyanNeon),
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onDelete,
            borderRadius: BorderRadius.circular(4),
            child: const Padding(
              padding: EdgeInsets.all(2.0),
              child: Icon(Icons.close, size: 14, color: Color(0xFF8CA3C7)),
            ),
          ),
        ],
      ),
    );
  }
}
