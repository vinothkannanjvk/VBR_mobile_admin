import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/background_scaffold.dart';
import '../widgets/app_top_bar.dart';
import 'side_menu_drawer.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = [
      {
        'icon': Icons.notifications_active_rounded,
        'iconColor': AppTheme.goldLight,
        'title': 'New Prediction Available 💡',
        'subtitle': "Malaysia 4D - Today's numbers are updated.",
        'time': '10:30 AM',
      },
      {
        'icon': Icons.workspace_premium_rounded,
        'iconColor': const Color(0xFFFFD54F),
        'title': 'VIP Number Alert 👑',
        'subtitle': "Today's VIP number is 9087.",
        'time': '09:15 AM',
      },
      {
        'icon': Icons.local_fire_department_rounded,
        'iconColor': const Color(0xFFFF7043),
        'title': 'Monthly Follow Update 🔥',
        'subtitle': 'November follow numbers are live.',
        'time': 'Yesterday',
      },
    ];

    return BackgroundScaffold(
      drawer: const SideMenuDrawer(currentRoute: '/notifications'),
      appBar: AppTopBar(
        title: 'Notifications',
        showBackButton: true,
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          itemCount: notifications.length,
          itemBuilder: (context, index) {
            final item = notifications[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0E1F42), Color(0xFF08142A)],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF1E3A70), width: 1.2),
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
                        color: (item['iconColor'] as Color).withOpacity(0.6),
                        width: 1.2,
                      ),
                    ),
                    child: Icon(
                      item['icon'] as IconData,
                      size: 20,
                      color: item['iconColor'] as Color,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title'] as String,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item['subtitle'] as String,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFF8CA3C7),
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item['time'] as String,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: AppTheme.goldLight.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

