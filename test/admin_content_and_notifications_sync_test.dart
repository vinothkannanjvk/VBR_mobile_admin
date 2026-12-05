import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/core/services/admin_api_service.dart';
import 'package:vbr/core/services/api_service.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/core/services/session_storage.dart';
import 'package:vbr/data/models/notification_model.dart';
import 'package:vbr/data/providers/app_provider.dart';
import 'package:vbr/data/repositories/admin_repository.dart';
import 'package:vbr/data/repositories/app_repository.dart';
import 'package:vbr/modules/about_us/controllers/about_us_controller.dart';
import 'package:vbr/modules/about_us/views/about_us_view.dart';
import 'package:vbr/modules/admin/controllers/admin_controller.dart';
import 'package:vbr/modules/notifications/controllers/notifications_controller.dart';
import 'package:vbr/modules/notifications/views/notifications_view.dart';
import 'package:vbr/modules/privacy/controllers/privacy_controller.dart';
import 'package:vbr/modules/terms/controllers/terms_controller.dart';

class SharedTestApiService implements IApiService, IAdminApiService {
  final Map<String, dynamic> appContents = {
    'about_us': {
      'contentType': 'about_us',
      'title': 'About Us',
      'content': 'Initial About Us text from backend.',
      'updatedAt': '24 Nov 2026',
    },
    'terms': {
      'contentType': 'terms',
      'title': 'Terms & Conditions',
      'content': '1. First initial term from backend.\n2. Second initial term from backend.',
      'updatedAt': '24 Nov 2026',
    },
    'privacy': {
      'contentType': 'privacy',
      'title': 'Privacy Policy',
      'content': '1. First privacy policy from backend.\n2. Second privacy policy from backend.',
      'updatedAt': '24 Nov 2026',
    },
  };

  final List<Map<String, dynamic>> notifications = [
    {
      'id': '1',
      'title': 'Initial 4D Alert',
      'message': 'Initial 4D prediction published.',
      'subtitle': 'Initial 4D prediction published.',
      'time': '10:00 AM',
      'date': '24 Nov 2026',
      'audience': 'All Countries',
      'isRead': false,
    },
  ];

  @override
  Future<Response> getRequest(String endpoint, {Map<String, dynamic>? query}) async {
    if (endpoint.contains('/content/about_us')) {
      return Response(statusCode: 200, body: appContents['about_us']);
    }
    if (endpoint.contains('/content/terms')) {
      return Response(statusCode: 200, body: appContents['terms']);
    }
    if (endpoint.contains('/content/privacy')) {
      return Response(statusCode: 200, body: appContents['privacy']);
    }
    if (endpoint.contains('/notifications')) {
      final country = query?['country']?.toString().toLowerCase();
      var list = List<Map<String, dynamic>>.from(notifications);
      if (country != null && country.isNotEmpty && country != 'all') {
        list = list.where((item) {
          final aud = (item['audience'] ?? 'All Countries').toString().toLowerCase();
          return aud == 'all' || aud == 'all countries' || aud.contains(country) || country.contains(aud);
        }).toList();
      }
      return Response(statusCode: 200, body: list);
    }
    return const Response(statusCode: 200, body: {});
  }

  @override
  Future<Response> postRequest(String endpoint, dynamic data) async {
    if (endpoint == '/notifications/read' && data is Map) {
      final id = data['id']?.toString();
      if (id == 'all') {
        for (var n in notifications) {
          n['isRead'] = true;
        }
      } else if (id != null) {
        for (var n in notifications) {
          if (n['id'] == id) {
            n['isRead'] = true;
          }
        }
      }
      return const Response(statusCode: 200, body: {'success': true});
    }
    return const Response(statusCode: 200, body: {'success': true});
  }

  // Admin Api Service methods
  @override
  Future<Response> getContent(String contentType) async {
    return Response(statusCode: 200, body: appContents[contentType] ?? {});
  }

  @override
  Future<Response> saveContent(Map<String, dynamic> data) async {
    final type = data['contentType'] ?? data['content_type'] ?? 'about_us';
    appContents[type] = Map<String, dynamic>.from(data);
    return Response(statusCode: 200, body: appContents[type]);
  }

  @override
  Future<Response> getNotifications() async {
    return Response(statusCode: 200, body: notifications);
  }

  @override
  Future<Response> sendNotification(Map<String, dynamic> data) async {
    final item = {
      'id': (notifications.length + 1).toString(),
      'title': data['title'] ?? '',
      'message': data['message'] ?? '',
      'subtitle': data['message'] ?? '',
      'time': 'Just now',
      'date': '30 Nov 2026',
      'audience': data['audience'] ?? 'All Countries',
      'isRead': false,
    };
    notifications.insert(0, item);
    return Response(statusCode: 200, body: item);
  }

  @override
  Future<Response> loginAdmin(String email, String password) async =>
      const Response(statusCode: 200, body: {'accessToken': 'test-token'});

  @override
  Future<Response> getDashboard() async => const Response(statusCode: 200, body: {});

  @override
  Future<Response> getVipNumbers({String? country}) async => const Response(statusCode: 200, body: []);

  @override
  Future<Response> saveVipNumbers(Map<String, dynamic> data) async => Response(statusCode: 200, body: data);

  @override
  Future<Response> deleteVipNumbers(String id) async => const Response(statusCode: 200, body: {'deleted': true});

  @override
  Future<Response> getResults({String? country}) async => const Response(statusCode: 200, body: []);

  @override
  Future<Response> saveResult(Map<String, dynamic> data) async => Response(statusCode: 200, body: data);

  @override
  Future<Response> deleteResult(String id) async => const Response(statusCode: 200, body: {'deleted': true});

  @override
  Future<Response> getSettings() async => const Response(statusCode: 200, body: {});

  @override
  Future<Response> updateProfile(Map<String, dynamic> data) async => const Response(statusCode: 200, body: {'success': true});

  @override
  Future<Response> changePassword(Map<String, dynamic> data) async => const Response(statusCode: 200, body: {'success': true});

  @override
  Future<Response> updateAppSettings(Map<String, dynamic> data) async => const Response(statusCode: 200, body: {'success': true});

  @override
  Future<Response> toggleRole(String roleId, bool isActive) async => const Response(statusCode: 200, body: {'success': true});

  @override
  Future<Response> getPredictions({String? country, String? segment}) async => const Response(statusCode: 200, body: []);

  @override
  Future<Response> savePredictions(Map<String, dynamic> data) async => Response(statusCode: 200, body: data);

  @override
  Future<Response> uploadImage(Map<String, dynamic> data) async => const Response(statusCode: 200, body: {});

  @override
  Future<Response> getMonthlyFollow({String? country, String? segment}) async => const Response(statusCode: 200, body: {'images': []});

  @override
  Future<Response> saveMonthlyFollowImage(Map<String, dynamic> data) async => const Response(statusCode: 200, body: {});

  @override
  Future<Response> deleteMonthlyFollowImage(String segmentKey) async => const Response(statusCode: 200, body: {});

  @override
  Future<Response> getProofs({String? country, String? segment}) async => const Response(statusCode: 200, body: []);

  @override
  Future<Response> saveProof(Map<String, dynamic> data) async => const Response(statusCode: 200, body: {});

  @override
  Future<Response> deleteProof(String id) async => const Response(statusCode: 200, body: {});

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late SharedTestApiService sharedApi;
  late AdminRepository adminRepository;
  late AdminController adminController;
  late AppRepository appRepository;
  late SessionService sessionService;

  setUp(() {
    Get.reset();
    Get.testMode = true;

    sharedApi = SharedTestApiService();
    Get.put<IApiService>(sharedApi);
    Get.put<IAdminApiService>(sharedApi);

    sessionService = SessionService(storage: MemorySessionStorage());
    Get.put<SessionService>(sessionService);

    adminRepository = AdminRepository(apiService: sharedApi);
    Get.put<IAdminRepository>(adminRepository);
    Get.put<AdminRepository>(adminRepository);
    adminController = AdminController(repository: adminRepository);
    Get.put<AdminController>(adminController);

    final appProvider = AppProvider(apiService: sharedApi);
    appRepository = AppRepository(provider: appProvider);
    Get.put<AppRepository>(appRepository);
  });

  tearDown(() {
    Get.reset();
  });

  group('1. About Us Admin Update & Mobile Dynamic Display', () {
    test('Admin edits About Us, saves to backend, and mobile app displays updated content', () async {
      // 1. Mobile app initially loads about us
      final aboutController = AboutUsController(repository: appRepository);
      Get.put<AboutUsController>(aboutController);
      await aboutController.loadAboutUs();
      expect(aboutController.aboutText.value, 'Initial About Us text from backend.');

      // 2. Admin panel updates About Us content
      adminController.selectedContentTab.value = 'about_us';
      adminController.contentTitleController.text = 'About VBR';
      adminController.contentBodyController.text =
          'VBR is the leading lottery analytics company founded in 2026 providing premium predictions.';
      await adminController.saveContent();

      // Verify backend was updated
      expect(
        sharedApi.appContents['about_us']['content'],
        'VBR is the leading lottery analytics company founded in 2026 providing premium predictions.',
      );

      // 3. Mobile app reloads / refreshes and immediately gets updated text without app update
      await aboutController.refreshContent();
      expect(
        aboutController.aboutText.value,
        'VBR is the leading lottery analytics company founded in 2026 providing premium predictions.',
      );
    });

    testWidgets('AboutUsView renders updated dynamic text and pull-to-refresh', (tester) async {
      final aboutController = AboutUsController(repository: appRepository);
      aboutController.aboutText.value = 'Dynamic real-time About Us content.';
      Get.put<AboutUsController>(aboutController);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: AboutUsView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dynamic real-time About Us content.'), findsOneWidget);
      expect(find.text('Version: 1.0.0'), findsOneWidget);
      expect(find.byType(RefreshIndicator), findsOneWidget);
    });
  });

  group('2. App Content (Terms & Privacy) Admin Update & Mobile Dynamic Display', () {
    test('Admin edits Terms and Conditions, and mobile TermsController displays updated terms', () async {
      final termsController = TermsController(repository: appRepository);
      Get.put<TermsController>(termsController);
      await termsController.loadTerms();

      expect(termsController.terms.length, 2);
      expect(termsController.terms.first, '1. First initial term from backend.');

      // Admin updates terms
      adminController.selectedContentTab.value = 'terms';
      adminController.contentTitleController.text = 'Terms & Conditions';
      adminController.contentBodyController.text =
          'Rule 1: Always verify draw numbers responsibly.\nRule 2: Subscription terms apply.\nRule 3: Must be 18+ to view.';
      await adminController.saveContent();

      // Mobile refreshes
      await termsController.refreshTerms();
      expect(termsController.terms.length, 3);
      expect(termsController.terms[0], 'Rule 1: Always verify draw numbers responsibly.');
      expect(termsController.terms[1], 'Rule 2: Subscription terms apply.');
      expect(termsController.terms[2], 'Rule 3: Must be 18+ to view.');
    });

    test('Admin edits Privacy Policy, and mobile PrivacyController displays updated policies', () async {
      final privacyController = PrivacyController(repository: appRepository);
      Get.put<PrivacyController>(privacyController);
      await privacyController.loadPrivacy();

      expect(privacyController.policies.length, 2);

      // Admin updates privacy policy
      adminController.selectedContentTab.value = 'privacy';
      adminController.contentTitleController.text = 'Privacy Policy';
      adminController.contentBodyController.text =
          'Privacy Clause A: We encrypt user sessions.\nPrivacy Clause B: No personal data is shared with third parties.';
      await adminController.saveContent();

      // Mobile refreshes
      await privacyController.refreshPrivacy();
      expect(privacyController.policies.length, 2);
      expect(privacyController.policies[0], 'Privacy Clause A: We encrypt user sessions.');
      expect(privacyController.policies[1], 'Privacy Clause B: No personal data is shared with third parties.');
    });
  });

  group('3. Notifications Creation, Push Alert, Audience Filtering & Read Status', () {
    test('Admin creates notification with audience, and mobile app receives it dynamically', () async {
      sessionService.updateSelectedCountry('malaysia');

      final notifController = NotificationsController(
        repository: appRepository,
        sessionService: sessionService,
      );
      Get.put<NotificationsController>(notifController);
      await notifController.loadNotifications(showLoading: false);

      expect(notifController.notifications.length, 1);
      expect(notifController.notifications.first.title, 'Initial 4D Alert');

      // Admin sends a Malaysia-specific notification
      adminController.notifTitleController.text = 'Super Jackpot Alert! 🔥';
      adminController.notifMessageController.text = 'Special draw happening this Wednesday!';
      adminController.notifAudience.value = 'Malaysia';
      await adminController.sendNotification();

      // Mobile refreshes notifications
      await notifController.loadNotifications(showLoading: false);

      expect(notifController.notifications.length, 2);
      final topNotif = notifController.notifications.first;
      expect(topNotif.title, 'Super Jackpot Alert! 🔥');
      expect(topNotif.subtitle, 'Special draw happening this Wednesday!');
      expect(topNotif.audience, 'Malaysia');
      expect(topNotif.isRead, isFalse);
      expect(topNotif.date, '30 Nov 2026');
      expect(notifController.unreadCount, 2);
    });

    test('Audience filtering ensures users only receive notifications intended for them', () async {
      // Singapore user
      sessionService.updateSelectedCountry('singapore');

      final notifController = NotificationsController(
        repository: appRepository,
        sessionService: sessionService,
      );
      Get.put<NotificationsController>(notifController);

      // Admin sends Malaysia-only notification
      adminController.notifTitleController.text = 'Malaysia Exclusive';
      adminController.notifMessageController.text = 'For Malaysia users only';
      adminController.notifAudience.value = 'Malaysia';
      await adminController.sendNotification();

      // Admin sends All Countries notification
      adminController.notifTitleController.text = 'Global Notice';
      adminController.notifMessageController.text = 'For everyone';
      adminController.notifAudience.value = 'All Countries';
      await adminController.sendNotification();

      await notifController.loadNotifications(showLoading: false);

      // Singapore user receives 'Global Notice' and 'Initial 4D Alert', but NOT 'Malaysia Exclusive'
      final titles = notifController.notifications.map((n) => n.title).toList();
      expect(titles.contains('Global Notice'), isTrue);
      expect(titles.contains('Initial 4D Alert'), isTrue);
      expect(titles.contains('Malaysia Exclusive'), isFalse);
    });

    test('Marking notification as read updates status and unread count', () async {
      sessionService.updateSelectedCountry('all');
      final notifController = NotificationsController(
        repository: appRepository,
        sessionService: sessionService,
      );
      Get.put<NotificationsController>(notifController);
      await notifController.loadNotifications(showLoading: false);

      expect(notifController.notifications.first.isRead, isFalse);
      expect(notifController.unreadCount, 1);

      // Mark single notification read
      await notifController.markAsRead(notifController.notifications.first.id);
      expect(notifController.notifications.first.isRead, isTrue);
      expect(notifController.unreadCount, 0);

      // Mark all read
      await notifController.markAllAsRead();
      expect(notifController.unreadCount, 0);
    });

    testWidgets('NotificationsView renders notifications, NEW badges, and date/time', (tester) async {
      final notifController = NotificationsController(
        repository: appRepository,
        sessionService: sessionService,
      );
      notifController.notifications.assignAll([
        const NotificationModel(
          id: '1',
          title: 'Special VIP Tip',
          subtitle: '9087 is trending',
          time: '11:00 AM',
          date: '30 Nov 2026',
          isRead: false,
          audience: 'All Countries',
          icon: Icons.lightbulb_outline,
          iconColor: Colors.amber,
        ),
        const NotificationModel(
          id: '2',
          title: 'Previous Draw Result',
          subtitle: 'Check the winning proofs',
          time: 'Yesterday',
          date: '29 Nov 2026',
          isRead: true,
          audience: 'All Countries',
          icon: Icons.workspace_premium_outlined,
          iconColor: Colors.green,
        ),
      ]);
      Get.put<NotificationsController>(notifController);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: NotificationsView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Special VIP Tip'), findsOneWidget);
      expect(find.text('9087 is trending'), findsOneWidget);
      expect(find.text('NEW'), findsOneWidget);
      expect(find.text('Unread'), findsOneWidget);
      expect(find.text('Read'), findsOneWidget);
      expect(find.text('Mark all as read'), findsOneWidget);

      // Tap on the unread notification to mark read
      await tester.tap(find.text('Special VIP Tip'));
      await tester.pumpAndSettle();
      expect(notifController.notifications.first.isRead, isTrue);
    });
  });
}
