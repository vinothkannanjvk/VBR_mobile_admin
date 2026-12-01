import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/background_scaffold.dart';
import 'logout_dialog.dart';

class SideMenuDrawer extends StatelessWidget {
  final String currentRoute;

  const SideMenuDrawer({
    super.key,
    required this.currentRoute,
  });

  @override
  Widget build(BuildContext context) {
    final drawerWidth = (MediaQuery.of(context).size.width * 0.82).clamp(280.0, 320.0);
    return Drawer(
      backgroundColor: const Color(0xFF071126),
      width: drawerWidth,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: AppTheme.backgroundGradient,
            ),
          ),
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: NeonWavesPainter(),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // User Profile Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Color(0xFF1B325E), width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.goldLight, width: 2),
                          color: const Color(0xFF0F224D),
                        ),
                        child: const Icon(
                          Icons.person_rounded,
                          size: 32,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'VBR User',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '+91 98765 42120',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: const Color(0xFF8CA3C7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Navigation Items List
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    children: [
                      // Country Selection (Directly above Settings)
                      _drawerItem(
                        icon: Icons.public_rounded,
                        title: 'Country Selection',
                        isSelected: currentRoute == '/select-country',
                        onTap: () {
                          Navigator.pop(context);
                          if (currentRoute != '/select-country') {
                            Navigator.pushNamed(context, '/select-country');
                          }
                        },
                      ),

                      // 1. Settings
                      _drawerItem(
                        icon: Icons.settings_rounded,
                        title: 'Settings',
                        isSelected: currentRoute == '/settings',
                        onTap: () {
                          Navigator.pop(context);
                          if (currentRoute != '/settings') {
                            Navigator.pushNamed(context, '/settings');
                          }
                        },
                      ),

                      // 2. Notifications
                      _drawerItem(
                        icon: Icons.notifications_rounded,
                        title: 'Notifications',
                        hasBadge: true,
                        isSelected: currentRoute == '/notifications',
                        onTap: () {
                          Navigator.pop(context);
                          if (currentRoute != '/notifications') {
                            Navigator.pushNamed(context, '/notifications');
                          }
                        },
                      ),

                      // 3. About Us
                      _drawerItem(
                        icon: Icons.info_outline_rounded,
                        title: 'About Us',
                        isSelected: currentRoute == '/about-us',
                        onTap: () {
                          Navigator.pop(context);
                          if (currentRoute != '/about-us') {
                            Navigator.pushNamed(context, '/about-us');
                          }
                        },
                      ),

                      // 4. Terms and Conditions
                      _drawerItem(
                        icon: Icons.article_outlined,
                        title: 'Terms and Conditions',
                        isSelected: currentRoute == '/terms',
                        onTap: () {
                          Navigator.pop(context);
                          if (currentRoute != '/terms') {
                            Navigator.pushNamed(context, '/terms');
                          }
                        },
                      ),

                      // 5. Privacy Policy
                      _drawerItem(
                        icon: Icons.privacy_tip_outlined,
                        title: 'Privacy Policy',
                        isSelected: currentRoute == '/privacy',
                        onTap: () {
                          Navigator.pop(context);
                          if (currentRoute != '/privacy') {
                            Navigator.pushNamed(context, '/privacy');
                          }
                        },
                      ),

                      // 6. Logout
                      _drawerItem(
                        icon: Icons.logout_rounded,
                        title: 'Logout',
                        isDanger: true,
                        onTap: () {
                          Navigator.pop(context);
                          showLogoutDialog(context);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    bool isSelected = false,
    bool hasBadge = false,
    bool isDanger = false,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: isSelected ? AppTheme.goldPrimary : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        dense: true,
        leading: Icon(
          icon,
          size: 20,
          color: isSelected
              ? Colors.black
              : (isDanger ? const Color(0xFFFF5252) : const Color(0xFFC7D7F0)),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected
                ? Colors.black
                : (isDanger ? const Color(0xFFFF5252) : Colors.white),
          ),
        ),
        trailing: hasBadge
            ? Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                ),
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}
