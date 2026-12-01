import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/background_scaffold.dart';
import '../widgets/app_top_bar.dart';
import 'side_menu_drawer.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  String _currentLanguage = 'English';
  final String _currentTheme = 'Dark';
  String _cacheSize = '12.5 MB';

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      drawer: const SideMenuDrawer(currentRoute: '/settings'),
      appBar: AppTopBar(
        title: 'Settings',
        showBackButton: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              // Notification Item
              _settingRow(
                icon: Icons.notifications_rounded,
                title: 'Notification',
                trailing: Switch(
                  value: _notificationsEnabled,
                  activeColor: Colors.white,
                  activeTrackColor: const Color(0xFF00E676),
                  inactiveThumbColor: Colors.grey,
                  inactiveTrackColor: const Color(0xFF09142C),
                  onChanged: (val) {
                    setState(() {
                      _notificationsEnabled = val;
                    });
                  },
                ),
              ),

              const SizedBox(height: 14),

              // Language Item
              _settingRow(
                icon: Icons.language_rounded,
                title: 'Language',
                trailing: _chevronValue('$_currentLanguage >'),
                onTap: () {
                  _showLanguageDialog();
                },
              ),

              const SizedBox(height: 14),

              // Theme Item
              _settingRow(
                icon: Icons.palette_rounded,
                title: 'Theme',
                trailing: _chevronValue('$_currentTheme >'),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Dark theme is active')),
                  );
                },
              ),

              const SizedBox(height: 14),

              // Clear Cache Item
              _settingRow(
                icon: Icons.delete_outline_rounded,
                title: 'Clear Cache',
                trailing: _chevronValue('$_cacheSize >'),
                onTap: () {
                  setState(() {
                    _cacheSize = '0.0 KB';
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Cache cleared successfully!')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _settingRow({
    required IconData icon,
    required String title,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
          children: [
            Icon(icon, size: 22, color: AppTheme.goldLight),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _chevronValue(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF8CA3C7),
      ),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF09142C),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppTheme.goldBorder),
        ),
        title: Text(
          'Select Language',
          style: GoogleFonts.poppins(color: AppTheme.goldLight, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const ['English'].map((lang) {
            return ListTile(
              title: Text(lang, style: const TextStyle(color: Colors.white)),
              trailing: _currentLanguage == lang
                  ? const Icon(Icons.check, color: AppTheme.goldLight)
                  : null,
              onTap: () {
                setState(() {
                  _currentLanguage = lang;
                });
                Navigator.pop(ctx);
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}
