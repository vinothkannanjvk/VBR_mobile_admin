import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/bindings/initial_binding.dart';
import 'package:vbr/core/constants/api_constants.dart';
import 'package:vbr/core/services/admin_api_service.dart';
import 'package:vbr/core/services/image_picker_service.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/core/widgets/fullscreen_image_viewer.dart';
import 'package:vbr/core/widgets/safe_image_display.dart';
import 'package:vbr/data/providers/results_provider.dart';
import 'package:vbr/data/repositories/admin_repository.dart';
import 'package:vbr/data/repositories/results_repository.dart';
import 'package:vbr/modules/admin/controllers/admin_controller.dart';
import 'package:vbr/modules/monthly_follow/controllers/monthly_follow_controller.dart';
import 'package:vbr/modules/monthly_follow/views/monthly_follow_view.dart';
import 'package:vbr/modules/result_proof/controllers/result_proof_controller.dart';
import 'package:vbr/modules/result_proof/views/result_proof_view.dart';

class FakeAdminApiService extends GetConnect implements IAdminApiService {
  final Map<String, String> uploadedImages = {};
  final List<Map<String, dynamic>> proofs = [];

  @override
  Future<Response> uploadImage(Map<String, dynamic> data) async {
    final fileName = data['fileName'] ?? 'uploaded_test.jpg';
    final url = 'http://localhost:4000/uploads/$fileName';
    uploadedImages[data['segment'] ?? 'mpt'] = url;
    return Response(
      statusCode: 200,
      body: {
        'success': true,
        'fileName': fileName,
        'fileUrl': url,
        'relativeUrl': '/uploads/$fileName',
      },
    );
  }

  @override
  Future<Response> loginAdmin(String email, String password) async =>
      const Response(statusCode: 200, body: {'accessToken': 'test-token'});

  @override
  Future<Response> getMonthlyFollow({String? country, String? segment}) async =>
      const Response(statusCode: 200, body: {'images': []});

  @override
  Future<Response> saveMonthlyFollowImage(Map<String, dynamic> data) async {
    uploadedImages[data['segmentKey'] ?? data['keyName'] ?? 'mpt'] = data['imageUrl'] ?? '';
    return Response(statusCode: 200, body: {'success': true, 'images': uploadedImages});
  }

  @override
  Future<Response> getProofs({String? country, String? segment}) async =>
      Response(statusCode: 200, body: proofs);

  @override
  Future<Response> deleteMonthlyFollowImage(String segmentKey) async {
    uploadedImages[segmentKey] = '';
    return Response(statusCode: 200, body: {'success': true});
  }

  @override
  Future<Response> saveProof(Map<String, dynamic> data) async {
    proofs.add(data);
    return Response(statusCode: 200, body: {'success': true, 'item': data});
  }

  @override
  Future<Response> deleteProof(String id) async {
    proofs.removeWhere((p) => p['id'] == id || p['segment'] == id);
    return Response(statusCode: 200, body: {'success': true});
  }

  @override
  Future<Response> changePassword(Map<String, dynamic> data) async => const Response(statusCode: 200);

  @override
  Future<Response> deleteResult(String id) async => const Response(statusCode: 200);

  @override
  Future<Response> deleteVipNumbers(String id) async => const Response(statusCode: 200);

  @override
  Future<Response> getContent(String contentType) async => const Response(statusCode: 200, body: {});

  @override
  Future<Response> getDashboard() async => const Response(statusCode: 200, body: {});

  @override
  Future<Response> getNotifications() async => const Response(statusCode: 200, body: []);

  @override
  Future<Response> getPredictions({String? country, String? segment}) async => const Response(statusCode: 200, body: []);

  @override
  Future<Response> getResults({String? country}) async => const Response(statusCode: 200, body: []);

  @override
  Future<Response> getSettings() async => const Response(statusCode: 200, body: {});

  @override
  Future<Response> getVipNumbers({String? country}) async => const Response(statusCode: 200, body: []);

  @override
  Future<Response> saveContent(Map<String, dynamic> data) async => const Response(statusCode: 200);

  @override
  Future<Response> savePredictions(Map<String, dynamic> data) async => const Response(statusCode: 200);

  @override
  Future<Response> saveResult(Map<String, dynamic> data) async => const Response(statusCode: 200, body: {});

  @override
  Future<Response> saveVipNumbers(Map<String, dynamic> data) async => const Response(statusCode: 200, body: {});

  @override
  Future<Response> sendNotification(Map<String, dynamic> data) async => const Response(statusCode: 200);

  @override
  Future<Response> toggleRole(String roleId, bool isActive) async => const Response(statusCode: 200);

  @override
  Future<Response> updateAppSettings(Map<String, dynamic> data) async => const Response(statusCode: 200);

  @override
  Future<Response> updateProfile(Map<String, dynamic> data) async => const Response(statusCode: 200);
}

void main() {
  late MockImagePickerService mockPicker;
  late FakeAdminApiService fakeApi;
  late ResultsRepository resultsRepo;
  late AdminRepository adminRepo;
  late AdminController adminController;

  setUp(() {
    Get.reset();
    Get.testMode = true;
    InitialBinding().dependencies();

    if (!Get.isRegistered<SessionService>()) {
      Get.put(SessionService());
    }

    mockPicker = MockImagePickerService();
    fakeApi = FakeAdminApiService();
    resultsRepo = ResultsRepository(provider: ResultsProvider());
    adminRepo = AdminRepository(apiService: fakeApi);

    adminController = AdminController(
      repository: adminRepo,
      resultsRepository: resultsRepo,
      imagePickerService: mockPicker,
      adminApiService: fakeApi,
    );

    Get.put<ResultsRepository>(resultsRepo);
    Get.put<AdminController>(adminController);
  });

  tearDown(() {
    Get.reset();
  });

  group('1. ApiConstants Image URL Resolver Tests', () {
    test('resolveImageUrl correctly resolves relative /uploads paths and assets', () {
      expect(ApiConstants.resolveImageUrl(null), equals(''));
      expect(ApiConstants.resolveImageUrl('   '), equals(''));
      expect(ApiConstants.resolveImageUrl('assets/images/logo.png'), equals('assets/images/logo.png'));

      final resolved = ApiConstants.resolveImageUrl('/uploads/proof_mpt_12345.png');
      expect(resolved, contains('/uploads/proof_mpt_12345.png'));
      expect(resolved, anyOf(startsWith('https://'), startsWith('http://')));
    });
  });

  group('2. Admin Weekly & Monthly Follow Image Management Tests', () {
    test('Upload, replace, and delete follow image for Malaysia Segments', () async {
      mockPicker.setMockImage(
        fileName: 'MPT_Follow_Target.png',
        bytes: Uint8List.fromList([1, 2, 3, 4]),
      );

      // 1. Initial State: Malaysia_mpt has default, but India starts empty
      expect(adminController.hasFollowImageFor('India'), isFalse);

      // 2. Upload Image for MPT
      await adminController.uploadFollowImage('Malaysia_mpt');
      expect(adminController.hasFollowImageFor('Malaysia_mpt'), isTrue);
      expect(adminController.getFollowImageUrlFor('Malaysia_mpt'), contains('/uploads/MPT_Follow_Target.png'));
      expect(adminController.getFollowDocNameFor('Malaysia_mpt'), equals('MPT_Follow_Target.png'));

      // Also synced with ResultsRepository
      expect(resultsRepo.getMonthlyFollowImage('mpt'), contains('/uploads/MPT_Follow_Target.png'));

      // 3. Replace Image
      mockPicker.setMockImage(
        fileName: 'MPT_Replaced_Target.png',
        bytes: Uint8List.fromList([5, 6, 7, 8]),
      );
      await adminController.replaceFollowImage('Malaysia_mpt');
      expect(adminController.getFollowImageUrlFor('Malaysia_mpt'), contains('MPT_Replaced_Target.png'));
      expect(adminController.getFollowDocNameFor('Malaysia_mpt'), equals('MPT_Replaced_Target.png'));

      // 4. Delete Image
      await adminController.deleteFollowImage('Malaysia_mpt');
      expect(adminController.hasFollowImageFor('Malaysia_mpt'), isFalse);
      expect(adminController.getFollowImageUrlFor('Malaysia_mpt'), equals(''));
      expect(resultsRepo.getMonthlyFollowImage('mpt'), equals(''));
    });

    test('Upload Follow image for Singapore and India segments independently', () async {
      // Singapore
      mockPicker.setMockImage(fileName: 'Singapore_Pools_Follow.jpg');
      await adminController.uploadFollowImage('Singapore');
      expect(adminController.hasFollowImageFor('Singapore'), isTrue);
      expect(adminController.getFollowImageUrlFor('Singapore'), contains('Singapore_Pools_Follow.jpg'));

      // India
      mockPicker.setMockImage(fileName: 'Kerala_Dear_Follow.jpg');
      await adminController.uploadFollowImage('India');
      expect(adminController.hasFollowImageFor('India'), isTrue);
      expect(adminController.getFollowImageUrlFor('India'), contains('Kerala_Dear_Follow.jpg'));
    });
  });

  group('3. Admin Result & Proof Image Management Tests', () {
    test('Upload, replace, and delete proof image for Malaysia Daily Draw', () async {
      mockPicker.setMockImage(
        fileName: 'DailyDraw_Proof.png',
        bytes: Uint8List.fromList([10, 20, 30]),
      );

      // 1. Upload Proof
      await adminController.uploadSegmentProof('Malaysia_daily_draw');
      expect(adminController.hasProofFor('Malaysia_daily_draw'), isTrue);
      expect(adminController.getProofUrlFor('Malaysia_daily_draw'), contains('DailyDraw_Proof.png'));

      // 2. Replace Proof
      mockPicker.setMockImage(fileName: 'DailyDraw_Proof_V2.png');
      await adminController.replaceSegmentProof('Malaysia_daily_draw');
      expect(adminController.getProofUrlFor('Malaysia_daily_draw'), contains('DailyDraw_Proof_V2.png'));

      // 3. Delete Proof
      await adminController.deleteSegmentProof('Malaysia_daily_draw');
      expect(adminController.hasProofFor('Malaysia_daily_draw'), isFalse);
    });
  });

  group('4. Mobile App MonthlyFollowController Synchronization Tests', () {
    test('Displays clean empty state when no image has been uploaded', () {
      final monthlyController = MonthlyFollowController(repository: resultsRepo);
      monthlyController.selectedCountry.value = 'India';
      monthlyController.selectedSegment.value = 'kerala_dear';
      monthlyController.loadMonthlyFollowImage();

      // No image uploaded for India
      expect(monthlyController.hasImage.value, isFalse);
      expect(monthlyController.imageUrl.value, equals(''));
    });

    test('Dynamically updates imageUrl and hasImage when image is uploaded in Admin panel', () async {
      final monthlyController = MonthlyFollowController(repository: resultsRepo);
      Get.put<MonthlyFollowController>(monthlyController);

      monthlyController.selectedCountry.value = 'India';
      monthlyController.selectedSegment.value = 'kerala_dear';
      monthlyController.loadMonthlyFollowImage();
      expect(monthlyController.hasImage.value, isFalse);

      // Admin uploads new image for India
      mockPicker.setMockImage(fileName: 'Admin_Uploaded_India.png');
      await adminController.uploadFollowImage('India');

      // Mobile controller instantly reflects uploaded image
      expect(monthlyController.hasImage.value, isTrue);
      expect(monthlyController.imageUrl.value, contains('Admin_Uploaded_India.png'));
    });
  });

  group('5. Mobile App ResultProofController Dynamic Proofs & Country Filter Tests', () {
    test('ResultProofController starts empty without static data and filters dynamic proofs country-wise', () {
      final emptyController = ResultProofController(repository: resultsRepo);
      expect(emptyController.filteredProofs, isEmpty);

      resultsRepo.addOrUpdateProof({
        'id': 'p1',
        'country': 'Malaysia',
        'segment': 'mpt',
        'market': 'Malaysia 4D (Magnum)',
        'date': '24 Nov 2026',
        'predicted': '9087',
        'result': '1st Prize: 9087',
        'status': '100% DIRECT HIT',
      });
      resultsRepo.addOrUpdateProof({
        'id': 'p2',
        'country': 'Malaysia',
        'segment': 'daily_draw',
        'market': 'Sports Toto 4D',
        'date': '24 Nov 2026',
        'predicted': '5678',
        'result': '1st Prize: 5678',
        'status': 'EXACT MATCH',
      });
      resultsRepo.addOrUpdateProof({
        'id': 'p3',
        'country': 'Singapore',
        'segment': 'singapore_pools',
        'market': 'Singapore Pools (4D)',
        'date': '24 Nov 2026',
        'predicted': '7806',
        'result': '1st Prize: 7806',
        'status': 'JACKPOT HIT',
      });
      resultsRepo.addOrUpdateProof({
        'id': 'p4',
        'country': 'India',
        'segment': 'kerala_dear',
        'market': 'Kerala Dear Lottery',
        'date': '24 Nov 2026',
        'predicted': '3140',
        'result': 'Super Prize: 3140',
        'status': 'VIP HIT',
      });

      final proofController = ResultProofController(repository: resultsRepo);
      Get.put<ResultProofController>(proofController);

      // All dynamic proofs
      expect(proofController.filteredProofs.length, equals(4));

      // Filter Malaysia
      proofController.filterByCountry('Malaysia');
      expect(proofController.filteredProofs.length, equals(2));
      expect(proofController.filteredProofs.every((p) => (p['market'] as String).contains('Malaysia') || (p['market'] as String).contains('Toto')), isTrue);

      // Filter Singapore
      proofController.filterByCountry('Singapore');
      expect(proofController.filteredProofs.length, equals(1));
      expect(proofController.filteredProofs.first['market'], contains('Singapore'));

      // Filter India
      proofController.filterByCountry('India');
      expect(proofController.filteredProofs.length, equals(1));
      expect(proofController.filteredProofs.first['market'], contains('Kerala'));

      // When country has no matches
      proofController.filterByCountry('NonExistentCountry');
      expect(proofController.filteredProofs.isEmpty, isTrue);
    });
  });

  group('6. UI Widget & Full Screen Zoom InteractiveViewer Tests', () {
    testWidgets('FullScreenImageViewer renders InteractiveViewer with pinch-to-zoom support', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: FullScreenImageViewer(
            imageUrl: 'assets/images/logo.png',
            title: 'Magnum Official Proof',
            subtitle: 'Magnum_MPT_Proof.png',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Magnum Official Proof'), findsOneWidget);
      expect(find.text('Magnum_MPT_Proof.png'), findsOneWidget);
      expect(find.text('Pinch to Zoom'), findsOneWidget);
      expect(find.byType(InteractiveViewer), findsOneWidget);

      final interactiveViewer = tester.widget<InteractiveViewer>(find.byType(InteractiveViewer));
      expect(interactiveViewer.panEnabled, isTrue);
      expect(interactiveViewer.minScale, lessThanOrEqualTo(0.5));
      expect(interactiveViewer.maxScale, greaterThanOrEqualTo(4.0));
    });

    testWidgets('MonthlyFollowView renders "No Image Uploaded Yet" when empty and zoom button when image uploaded', (tester) async {
      final monthlyController = MonthlyFollowController(repository: resultsRepo);
      Get.put<MonthlyFollowController>(monthlyController);

      monthlyController.selectedCountry.value = 'India';
      monthlyController.selectedSegment.value = 'kerala_dear';
      monthlyController.loadMonthlyFollowImage();

      await tester.pumpWidget(
        const GetMaterialApp(
          home: MonthlyFollowView(),
        ),
      );
      await tester.pumpAndSettle();

      // Empty State
      expect(find.text('No Image Uploaded Yet'), findsOneWidget);

      // Update with uploaded image
      monthlyController.imageUrl.value = 'assets/images/logo.png';
      monthlyController.hasImage.value = true;
      await tester.pumpAndSettle();

      expect(find.text('No Image Uploaded Yet'), findsNothing);
      expect(find.text('Full Screen Zoom'), findsOneWidget);
      expect(find.byType(InteractiveViewer), findsOneWidget);
    });

    testWidgets('ResultProofView displays verified proofs and country filter chips', (tester) async {
      resultsRepo.addOrUpdateProof({
        'id': 'p_my',
        'country': 'Malaysia',
        'segment': 'mpt',
        'market': 'Malaysia 4D (Magnum)',
        'date': '24 Nov 2026',
        'predicted': '9087',
        'result': '1st Prize: 9087',
        'status': '100% DIRECT HIT',
      });
      resultsRepo.addOrUpdateProof({
        'id': 'p_sg',
        'country': 'Singapore',
        'segment': 'singapore_pools',
        'market': 'Singapore Pools (4D)',
        'date': '24 Nov 2026',
        'predicted': '7806',
        'result': '1st Prize: 7806',
        'status': 'EXACT MATCH',
      });

      final proofController = ResultProofController(repository: resultsRepo);
      Get.put<ResultProofController>(proofController);

      await tester.pumpWidget(
        const GetMaterialApp(
          home: ResultProofView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Verified Winning Proofs'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Malaysia'), findsOneWidget);
      expect(find.text('Singapore'), findsOneWidget);
      expect(find.text('India'), findsOneWidget);

      // Tap Singapore filter chip
      await tester.tap(find.text('Singapore'));
      await tester.pumpAndSettle();

      expect(proofController.selectedCountry.value, equals('Singapore'));
      expect(find.text('Singapore Pools (4D)'), findsOneWidget);
      expect(find.text('Malaysia 4D (Magnum)'), findsNothing);
    });

    testWidgets('SafeImageDisplay renders safely without dart:io namespace error', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                SafeImageDisplay(imagePath: 'assets/images/logo.png'),
                SafeImageDisplay(imagePath: 'http://localhost:4000/uploads/test.png'),
                SafeImageDisplay(imagePath: 'https://images.unsplash.com/photo-test.png'),
                SafeImageDisplay(imagePath: 'blob:http://localhost:4000/blob-123'),
                SafeImageDisplay(imagePath: '/mock/local/file_image.png'),
                SafeImageDisplay(imagePath: 'proof_singapore_23nov.png'),
                SafeImageDisplay(imagePath: ''),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(SafeImageDisplay), findsNWidgets(7));
    });
  });
}
