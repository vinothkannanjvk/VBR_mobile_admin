import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/background_scaffold.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/country_flag.dart';
import 'side_menu_drawer.dart';

class ResultsHistoryScreen extends StatefulWidget {
  final int initialTabIndex; // 0 for Latest, 1 for All

  const ResultsHistoryScreen({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  State<ResultsHistoryScreen> createState() => _ResultsHistoryScreenState();
}

class _ResultsHistoryScreenState extends State<ResultsHistoryScreen> {
  late int _selectedTab;
  String _selectedCountryFilter = 'All';

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTabIndex;
  }

  final List<Map<String, dynamic>> _latestResults = [
    {
      'country': CountryType.malaysia,
      'title': 'Malaysia 4D',
      'date': '15 Nov 2025',
      'prize': '1st: 1234',
    },
    {
      'country': CountryType.singapore,
      'title': 'Singapore 4D',
      'date': '15 Nov 2025',
      'prize': '1st: 5678',
    },
    {
      'country': CountryType.india,
      'title': 'Kerala Lottery',
      'date': '15 Nov 2025',
      'prize': '1st: 9876',
    },
  ];

  final List<Map<String, dynamic>> _allResults = [
    {
      'country': CountryType.malaysia,
      'filter': 'Malaysia',
      'title': 'Malaysia 4D',
      'date': '15 Nov 2025',
      'prize': '1st: 1234',
    },
    {
      'country': CountryType.malaysia,
      'filter': 'Malaysia',
      'title': 'Malaysia 3D',
      'date': '15 Nov 2025',
      'prize': '1st: 987',
    },
    {
      'country': CountryType.singapore,
      'filter': 'Singapore',
      'title': 'Singapore 4D',
      'date': '15 Nov 2025',
      'prize': '1st: 4567',
    },
    {
      'country': CountryType.india,
      'filter': 'India',
      'title': 'India (Kerala)',
      'date': '14 Nov 2025',
      'prize': '1st: 7625',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filteredAll = _selectedCountryFilter == 'All'
        ? _allResults
        : _allResults.where((r) => r['filter'] == _selectedCountryFilter).toList();

    return BackgroundScaffold(
      drawer: const SideMenuDrawer(currentRoute: '/results-history'),
      appBar: AppTopBar(
        title: 'Results History',
        showBackButton: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),

            // Segmented Control: Latest vs All
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFF09142A),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xFF1E3A70)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _tabButton('Latest', 0),
                  ),
                  Expanded(
                    child: _tabButton('All', 1),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // If "All" tab selected, show filter chips row
            if (_selectedTab == 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _filterChip('All'),
                    _filterChip('Malaysia'),
                    _filterChip('Singapore'),
                    _filterChip('India'),
                  ],
                ),
              ),

            const SizedBox(height: 10),

            // Results List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                itemCount: _selectedTab == 0 ? _latestResults.length : filteredAll.length,
                itemBuilder: (context, index) {
                  final item = _selectedTab == 0 ? _latestResults[index] : filteredAll[index];
                  return _resultCard(item);
                },
              ),
            ),

            // Bottom "View More ->" Button for Latest tab
            if (_selectedTab == 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedTab = 1;
                    });
                  },
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    width: double.infinity,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: const Color(0xFF29B6F6)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0D47A1).withOpacity(0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'View More  →',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(String text, int index) {
    final isActive = _selectedTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF1976D2) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          border: isActive
              ? Border.all(color: const Color(0xFF4FC3F7), width: 1.2)
              : null,
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: const Color(0xFF1976D2).withOpacity(0.5),
                    blurRadius: 8,
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isActive ? Colors.white : const Color(0xFF8CA3C7),
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterChip(String label) {
    final isSelected = _selectedCountryFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCountryFilter = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : const Color(0xFF0B1736),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.cyanNeon : const Color(0xFF1E3A70),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? const Color(0xFF081229) : Colors.white70,
          ),
        ),
      ),
    );
  }

  Widget _resultCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
          CountryFlagBadge(
            country: item['country'] as CountryType,
            size: 36,
            borderColor: AppTheme.goldLight,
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
                const SizedBox(height: 2),
                Text(
                  item['date'] as String,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: const Color(0xFF8CA3C7),
                  ),
                ),
              ],
            ),
          ),
          // Prize pill with "+"
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF081226),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.goldBorder, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item['prize'] as String,
                  style: GoogleFonts.rajdhani(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    color: AppTheme.goldLight,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.add_rounded,
                  size: 14,
                  color: AppTheme.goldLight,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

