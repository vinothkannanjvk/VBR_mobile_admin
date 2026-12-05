import '../utils/app_date_utils.dart';

class AppConstants {
  static const String appName = 'VBR - 3D & 4D Prediction Analyst';
  static const String appVersion = '1.0.0';
  static const String subtitle = '3D & 4D Prediction Analyst';
  static String get currentDateStr => AppDateUtils.todaySlashDate();
}

