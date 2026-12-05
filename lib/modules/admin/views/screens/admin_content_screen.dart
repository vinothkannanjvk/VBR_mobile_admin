import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/widgets/vbr_logo.dart';
import '../../controllers/admin_controller.dart';
import '../../widgets/admin_common_widgets.dart';

class AdminContentScreen extends StatelessWidget {
  final AdminController controller;

  const AdminContentScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Sub-tabs: Welcome, About Us, Terms & Conditions, Privacy Policy
          Obx(() {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSubTab('welcome', 'Welcome'),
                  const SizedBox(width: 8),
                  _buildSubTab('about_us', 'About Us'),
                  const SizedBox(width: 8),
                  _buildSubTab('terms', 'Terms & Conditions'),
                  const SizedBox(width: 8),
                  _buildSubTab('privacy', 'Privacy Policy'),
                ],
              ),
            );
          }),
          const SizedBox(height: 16),

          // Main Editor & Previews
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 800;

              final editorCard = AdminCard(
                title: 'Edit Content',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title Field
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
                            '${controller.contentTitleController.text.length} / 100',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: const Color(0xFF7A93B8),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      AdminInputField(
                        controller: controller.contentTitleController,
                        hintText: 'Content title',
                        onChanged: (_) => controller.update(),
                      ),
                      const SizedBox(height: 14),

                      // Rich Text Editor Toolbar
                      Text(
                        'Content',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFC7D7F0),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF071430),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                          border: Border.all(color: const Color(0xFF1E3D75), width: 1.1),
                        ),
                        child: Wrap(
                          spacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F224D),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Paragraph',
                                    style: GoogleFonts.poppins(fontSize: 11, color: Colors.white),
                                  ),
                                  const Icon(Icons.arrow_drop_down, size: 14, color: AppColors.goldLight),
                                ],
                              ),
                            ),
                            _buildToolIcon(Icons.format_bold),
                            _buildToolIcon(Icons.format_italic),
                            _buildToolIcon(Icons.format_underlined),
                            _buildToolIcon(Icons.format_strikethrough),
                            _buildToolIcon(Icons.format_list_bulleted),
                            _buildToolIcon(Icons.format_list_numbered),
                            _buildToolIcon(Icons.link),
                            _buildToolIcon(Icons.image_outlined),
                          ],
                        ),
                      ),
                      // Textarea
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF040C20),
                          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
                          border: Border.all(color: const Color(0xFF1E3D75), width: 1.1),
                        ),
                        child: TextField(
                          controller: controller.contentBodyController,
                          maxLines: 8,
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            color: Colors.white,
                            height: 1.5,
                          ),
                          onChanged: (_) => controller.update(),
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.all(12),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${controller.contentBodyController.text.length} / 2000',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: const Color(0xFF7A93B8),
                          ),
                        ),
                      ),
                    ],
                  ),
                );

              final rightSection = Column(
                children: [
                  // Logo / Banner Card
                  AdminCard(
                    title: 'Logo / Banner',
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          height: 80,
                          decoration: BoxDecoration(
                            color: const Color(0xFF050E24),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF1E3D75), width: 1),
                          ),
                          child: const Center(
                            child: VbrLogo(size: 1.2, showSubtitle: true),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: AdminButton(
                                text: '🔄 Change Image',
                                isSecondary: true,
                                isSmall: true,
                                onPressed: () {},
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: AdminButton(
                                text: '🗑️ Remove',
                                isSecondary: true,
                                isSmall: true,
                                onPressed: () {},
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Recommended: 1200 x 400 px, JPG or PNG (Max 5 MB)',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: const Color(0xFF7A93B8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Content Preview Card
                  AdminCard(
                    title: 'Content Preview',
                    child: GetBuilder<AdminController>(
                      builder: (ctrl) {
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF06112C),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF1E3D75), width: 1),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ctrl.contentTitleController.text,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.goldText,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                ctrl.contentBodyController.text,
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: const Color(0xFFC7D7F0),
                                  height: 1.4,
                                ),
                                maxLines: 6,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Save Changes button
                  AdminButton(
                    text: '💾 Save Changes',
                    width: isMobile ? double.infinity : null,
                    onPressed: controller.saveContent,
                  ),
                ],
              );

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: editorCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 4, child: rightSection),
                  ],
                );
              } else {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    editorCard,
                    const SizedBox(height: 16),
                    rightSection,
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSubTab(String type, String label) {
    final isSelected = controller.selectedContentTab.value == type;
    return InkWell(
      onTap: () => controller.switchContentTab(type),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.goldPrimary : const Color(0xFF0A183C),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.goldBorder : const Color(0xFF1E3D75),
            width: 1.1,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.black : const Color(0xFF8CA3C7),
          ),
        ),
      ),
    );
  }

  Widget _buildToolIcon(IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, size: 16, color: const Color(0xFF8CA3C7)),
        ),
      ),
    );
  }
}
