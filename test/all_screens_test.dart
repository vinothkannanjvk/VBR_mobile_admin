import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vbr/screens/splash_screen.dart';
import 'package:vbr/screens/welcome_screen.dart';
import 'package:vbr/screens/select_country_screen.dart';
import 'package:vbr/screens/result_proof_screen.dart';
import 'package:vbr/screens/country_home_screen.dart';
import 'package:vbr/screens/mpt_screen.dart';
import 'package:vbr/screens/pool_screen.dart';
import 'package:vbr/screens/india_home_screen.dart';
import 'package:vbr/screens/kerala_guessing_screen.dart';
import 'package:vbr/screens/results_history_screen.dart';
import 'package:vbr/screens/vip_watch_screen.dart';
import 'package:vbr/screens/monthly_follow_screen.dart';
import 'package:vbr/screens/settings_screen.dart';
import 'package:vbr/screens/notifications_screen.dart';
import 'package:vbr/screens/about_us_screen.dart';
import 'package:vbr/screens/terms_conditions_screen.dart';
import 'package:vbr/screens/privacy_policy_screen.dart';
import 'package:vbr/screens/logout_dialog.dart';

void main() {
  testWidgets('Test rendering of all 19 Figma screens', (WidgetTester tester) async {
    // Standard phone dimensions (390 x 844)
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final screens = <String, Widget>{
      '01_Splash': const SplashScreen(),
      '02_Welcome': const WelcomeScreen(),
      '03_SelectCountry': const SelectCountryScreen(),
      '04_CountryHome': const CountryHomeScreen(),
      '05_MPT': const MptScreen(),
      '06_Pool': const PoolScreen(),
      '07_IndiaHome': const IndiaHomeScreen(),
      '08_KeralaGuessing': const KeralaGuessingScreen(),
      '09_ResultsLatest': const ResultsHistoryScreen(initialTabIndex: 0),
      '10_ResultsAll': const ResultsHistoryScreen(initialTabIndex: 1),
      '11_VIPWatch': const VipWatchScreen(),
      '12_MonthlyFollow': const MonthlyFollowScreen(),
      '14_Settings': const SettingsScreen(),
      '15_Notifications': const NotificationsScreen(),
      '16_AboutUs': const AboutUsScreen(),
      '17_Terms': const TermsConditionsScreen(),
      '18_Privacy': const PrivacyPolicyScreen(),
      '19_Logout': const LogoutScreen(),
      'ResultProof': const ResultProofScreen(),
    };

    for (final entry in screens.entries) {
      await tester.pumpWidget(
        MaterialApp(
          home: entry.value,
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      final err = tester.takeException();
      if (err != null) {
        debugPrint('ERROR in ${entry.key}: $err');
      }
      expect(err, isNull, reason: 'Failed on screen ${entry.key}');
    }
  });
}
