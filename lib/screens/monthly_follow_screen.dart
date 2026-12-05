import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/utils/app_date_utils.dart';
import '../core/widgets/safe_image_display.dart';
import '../theme/app_theme.dart';
import '../widgets/background_scaffold.dart';
import '../widgets/app_top_bar.dart';
import 'side_menu_drawer.dart';

class MonthlyFollowScreen extends StatefulWidget {
  const MonthlyFollowScreen({super.key});

  @override
  State<MonthlyFollowScreen> createState() => _MonthlyFollowScreenState();
}

class _MonthlyFollowScreenState extends State<MonthlyFollowScreen> {
  DateTime _selectedMonthDate = DateTime(2026, 12, 1);
  late String _currentMonth = AppDateUtils.formatMonthYear(_selectedMonthDate);
  String _country = 'Malaysia';
  String _segmentName = 'Daily Draw Grand Dragon / 9 Lotto';
  final String _imagePath = 'assets/images/monthly_follow_daily_draw.jpg';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      if (args['country'] != null) {
        final c = args['country'].toString().toLowerCase();
        if (c.contains('singapore')) {
          _country = 'Singapore';
          _segmentName = 'Singapore Pools';
        } else if (c.contains('malaysia')) {
          _country = 'Malaysia';
          _segmentName = 'Magnum, Da Ma Cai, Sports Toto, MPT';
        }
      }
      if (args['segment'] != null) {
        final s = args['segment'].toString().toLowerCase();
        if (s.contains('daily') || s.contains('grand')) {
          _segmentName = 'Daily Draw Grand Dragon / 9 Lotto';
        } else if (s.contains('east') || s.contains('sabah')) {
          _segmentName = 'Sabah 88, Sarawak, Sandakan';
        } else if (s.contains('mpt') || s.contains('magnum')) {
          _segmentName = 'Magnum, Da Ma Cai, Sports Toto, MPT';
        }
      }
      if (args['segmentName'] != null) {
        _segmentName = args['segmentName'].toString();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundScaffold(
      drawer: const SideMenuDrawer(currentRoute: '/monthly-follow'),
      appBar: const AppTopBar(
        title: 'Monthly Follow Number',
        showBackButton: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Country & Selected Segment Name
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F224D), Color(0xFF081430)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: AppTheme.goldBorder,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _country,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0E224E), Color(0xFF071430)],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: AppTheme.goldBorder,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.goldPrimary.withOpacity(0.25),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Text(
                  _segmentName,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.goldLight,
                    letterSpacing: 0.3,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Month Selector
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F224D), Color(0xFF081430)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: const Color(0xFF1E3A70)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(
                        Icons.arrow_back_ios_rounded,
                        color: AppTheme.goldLight,
                        size: 14,
                      ),
                      onPressed: () {
                        setState(() {
                          _selectedMonthDate = AppDateUtils.addMonths(_selectedMonthDate, -1);
                          _currentMonth = AppDateUtils.formatMonthYear(_selectedMonthDate);
                        });
                      },
                    ),
                    const SizedBox(width: 14),
                    Text(
                      _currentMonth,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 14),
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: AppTheme.goldLight,
                        size: 14,
                      ),
                      onPressed: () {
                        setState(() {
                          _selectedMonthDate = AppDateUtils.addMonths(_selectedMonthDate, 1);
                          _currentMonth = AppDateUtils.formatMonthYear(_selectedMonthDate);
                        });
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Dynamic image container uploaded through admin panel
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 350, maxHeight: 600),
                decoration: BoxDecoration(
                  color: const Color(0xFF060F24),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppTheme.goldBorder,
                    width: 1.6,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.goldPrimary.withOpacity(0.25),
                      blurRadius: 16,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: InteractiveViewer(
                    panEnabled: true,
                    minScale: 0.8,
                    maxScale: 3.5,
                    child: _buildImage(_imagePath),
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage(String path) {
    if (path.trim().isEmpty) return _buildPlaceholder();
    return SafeImageDisplay(
      imagePath: path,
      fit: BoxFit.contain,
      placeholderBuilder: (context) => _buildPlaceholder(),
      errorBuilder: (context, error) => _buildPlaceholder(),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.image_outlined, size: 48, color: AppTheme.goldLight),
          const SizedBox(height: 10),
          Text(
            'Monthly Follow Image',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.goldLight,
            ),
          ),
        ],
      ),
    );
  }
}
