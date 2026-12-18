import '../models/notification_model.dart';
import '../providers/app_provider.dart';

class AppRepository {
  final AppProvider provider;

  AppRepository({required this.provider});

  List<NotificationModel> getNotifications() => provider.getNotifications();

  Future<List<NotificationModel>> fetchNotifications({String? country}) =>
      provider.fetchNotifications(country: country);

  Future<bool> markNotificationAsRead(String id) =>
      provider.markNotificationAsRead(id);

  Future<bool> registerDeviceToken({
    required String token,
    String platform = 'android',
    String? country,
    String? userId,
  }) =>
      provider.registerDeviceToken(
        token: token,
        platform: platform,
        country: country,
        userId: userId,
      );

  Map<String, dynamic> getUserProfile() => provider.getUserProfile();

  List<String> getTerms() => provider.getTerms();

  Future<List<String>> fetchTerms() => provider.fetchTerms();

  List<String> getPrivacyPolicies() => provider.getPrivacyPolicies();

  Future<List<String>> fetchPrivacyPolicies() => provider.fetchPrivacyPolicies();

  String getAboutUs() => provider.getAboutUs();

  Future<String> fetchAboutUs() => provider.fetchAboutUs();

  Future<Map<String, dynamic>> fetchContent(String type) =>
      provider.fetchContent(type);
}
