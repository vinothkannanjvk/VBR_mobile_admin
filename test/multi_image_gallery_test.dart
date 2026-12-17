import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/bindings/initial_binding.dart';
import 'package:vbr/core/services/admin_api_service.dart';
import 'package:vbr/core/services/image_picker_service.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/core/widgets/fullscreen_image_viewer.dart';
import 'package:vbr/data/providers/results_provider.dart';
import 'package:vbr/data/repositories/admin_repository.dart';
import 'package:vbr/data/repositories/results_repository.dart';
import 'package:vbr/modules/admin/controllers/admin_controller.dart';
import 'package:vbr/modules/admin/views/screens/admin_results_proof_screen.dart';
import 'package:vbr/modules/admin/views/screens/admin_weekly_monthly_follow_screen.dart';
import 'package:vbr/modules/monthly_follow/controllers/monthly_follow_controller.dart';
import 'package:vbr/modules/monthly_follow/views/monthly_follow_view.dart';
import 'package:vbr/modules/result_proof/controllers/result_proof_controller.dart';
import 'package:vbr/modules/result_proof/views/result_proof_view.dart';

class _MultiImageFakeAdminApi extends GetConnect implements IAdminApiService {
  final Map<String, List<String>> followImageLists = {};
  final Map<String, List<String>> proofImageLists = {};
  final List<Map<String, dynamic>> savedResults = [];

  @override
  Future<Response> uploadImage(Map<String, dynamic> data) async {
    final fileName = data['fileName'] ?? 'image.png';
    return Response(
      statusCode: 200,
      body: {
        'success': true,
        'fileName': fileName,
        'fileUrl': 'http://localhost:4000/uploads/$fileName',
        'relativeUrl': '/uploads/$fileName',
      },
    );
  }

  @override
  Future<Response> getMonthlyFollow({String? country, String? segment}) async {
    final images = followImageLists.entries
        .map((e) => {
              'keyName': e.key,
              'segment': e.key.replaceFirst('Malaysia_', ''),
              'imageUrl': e.value.isNotEmpty ? e.value.first : '',
              'imageUrls': e.value,
            })
        .toList();
    return Response(statusCode: 200, body: {'images': images});
  }

  @override
  Future<Response> saveMonthlyFollowImage(Map<String, dynamic> data) async {
    final key = data['keyName']?.toString() ?? 'Malaysia_mpt';
    final urls = (data['imageUrls'] as List?)?.map((e) => e.toString()).toList() ?? [];
    followImageLists[key] = urls;
    return Response(statusCode: 200, body: {'success': true, 'imageUrls': urls});
  }

  @override
  Future<Response> deleteMonthlyFollowImage(String segmentKey) async {
    followImageLists.remove(segmentKey);
    followImageLists.remove('Malaysia_$segmentKey');
    return const Response(statusCode: 200, body: {'deleted': true});
  }

  @override
  Future<Response> saveResult(Map<String, dynamic> data) async {
    savedResults.add(data);
    final seg = data['segment']?.toString() ?? 'mpt';
    final urls = (data['proofUrls'] as List?)?.map((e) => e.toString()).toList() ?? [];
    proofImageLists[seg] = urls;
    return Response(statusCode: 200, body: {'id': data['id'] ?? 'res-1', ...data});
  }

  @override
  Future<Response> getProofs({String? country, String? segment}) async =>
      const Response(statusCode: 200, body: []);

  @override
  Future<Response> saveProof(Map<String, dynamic> data) async =>
      const Response(statusCode: 200, body: {'success': true});

  @override
  Future<Response> deleteProof(String id) async {
    proofImageLists.remove(id);
    return const Response(statusCode: 200, body: {'deleted': true});
  }

  @override
  Future<Response> loginAdmin(String email, String password) async => const Response(statusCode: 200);
  @override
  Future<Response> getDashboard() async => const Response(statusCode: 200, body: {});
  @override
  Future<Response> getVipNumbers({String? country}) async => const Response(statusCode: 200, body: []);
  @override
  Future<Response> saveVipNumbers(Map<String, dynamic> data) async => const Response(statusCode: 200, body: {});
  @override
  Future<Response> deleteVipNumbers(String id) async => const Response(statusCode: 200);
  @override
  Future<Response> getResults({String? country}) async => const Response(statusCode: 200, body: []);
  @override
  Future<Response> deleteResult(String id) async => const Response(statusCode: 200);
  @override
  Future<Response> getNotifications() async => const Response(statusCode: 200, body: []);
  @override
  Future<Response> sendNotification(Map<String, dynamic> data) async => const Response(statusCode: 200);
  @override
  Future<Response> getContent(String contentType) async => const Response(statusCode: 200, body: {});
  @override
  Future<Response> saveContent(Map<String, dynamic> data) async => const Response(statusCode: 200);
  @override
  Future<Response> getSettings() async => const Response(statusCode: 200, body: {});
  @override
  Future<Response> updateProfile(Map<String, dynamic> data) async => const Response(statusCode: 200);
  @override
  Future<Response> changePassword(Map<String, dynamic> data) async => const Response(statusCode: 200);
  @override
  Future<Response> updateAppSettings(Map<String, dynamic> data) async => const Response(statusCode: 200);
  @override
  Future<Response> toggleRole(String roleId, bool isActive) async => const Response(statusCode: 200);
  @override
  Future<Response> getPredictions({String? country, String? segment}) async => const Response(statusCode: 200, body: []);
  @override
  Future<Response> savePredictions(Map<String, dynamic> data) async => const Response(statusCode: 200);
}

List<PickedImageData> _makeMockImages(String prefix, int count) {
  return List.generate(
    count,
    (i) => PickedImageData(
      fileName: '${prefix}_${i + 1}.png',
      bytes: Uint8List.fromList([137, 80, 78, 71, i + 1]),
      path: '/mock/${prefix}_${i + 1}.png',
    ),
  );
}

void main() {
  late MockImagePickerService mockPicker;
  late _MultiImageFakeAdminApi fakeApi;
  late ResultsRepository resultsRepo;
  late AdminController adminController;

  setUp(() {
    Get.reset();
    Get.testMode = true;
    InitialBinding().dependencies();
    if (!Get.isRegistered<SessionService>()) {
      Get.put(SessionService());
    }

    mockPicker = MockImagePickerService();
    fakeApi = _MultiImageFakeAdminApi();
    resultsRepo = ResultsRepository(provider: ResultsProvider());
    final adminRepo = AdminRepository(apiService: fakeApi);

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

  test('Follow section supports 7+ images, add/replace/delete individually, and keeps segments separate', () async {
    mockPicker.setMockImages(_makeMockImages('follow_mpt', 7));
    await adminController.addFollowImages('Malaysia_mpt');

    expect(adminController.getFollowImageUrlsFor('Malaysia_mpt').length, 7);
    expect(fakeApi.followImageLists['Malaysia_mpt']?.length, 7);
    expect(resultsRepo.getMonthlyFollowImages('Malaysia_mpt').length, 7);

    // Other segments remain separate (Singapore is NOT polluted by Malaysia MPT or daily_draw)
    mockPicker.setMockImages(_makeMockImages('follow_sg', 2));
    await adminController.addFollowImages('Singapore');
    expect(adminController.getFollowImageUrlsFor('Singapore').length, 2);
    expect(adminController.getFollowImageUrlsFor('Malaysia_mpt').length, 7);

    // Add 1 more image to Malaysia_mpt -> total 8
    mockPicker.setMockImages(_makeMockImages('follow_extra', 1));
    await adminController.addFollowImages('Malaysia_mpt');
    expect(adminController.getFollowImageUrlsFor('Malaysia_mpt').length, 8);

    // Replace individual image at index 3
    mockPicker.setMockImage(fileName: 'follow_replaced_4.png');
    await adminController.replaceFollowImageAt('Malaysia_mpt', 3);
    expect(adminController.getFollowImageUrlsFor('Malaysia_mpt').length, 8);
    expect(adminController.getFollowImageUrlsFor('Malaysia_mpt')[3], contains('follow_replaced_4.png'));

    // Delete individual image at index 2 -> remaining 7
    await adminController.deleteFollowImageAt('Malaysia_mpt', 2);
    expect(adminController.getFollowImageUrlsFor('Malaysia_mpt').length, 7);
    expect(fakeApi.followImageLists['Malaysia_mpt']?.length, 7);

    // MonthlyFollowController reflects all 7 images cleanly for Malaysia_mpt and 2 for Singapore
    final mfController = MonthlyFollowController(repository: resultsRepo);
    mfController.selectedCountry.value = 'Malaysia';
    mfController.selectedSegment.value = 'mpt';
    mfController.loadMonthlyFollowImage();
    expect(mfController.imageUrls.length, 7);

    mfController.selectedCountry.value = 'Singapore';
    mfController.selectedSegment.value = 'singapore_pools';
    mfController.loadMonthlyFollowImage();
    expect(mfController.imageUrls.length, 2);
  });

  test('Results & Proof supports 7+ images, add/replace/delete individually, and syncs to mobile', () async {
    mockPicker.setMockImages(_makeMockImages('proof_sg', 7));
    await adminController.addSegmentProofImages('Singapore');

    expect(adminController.getProofUrlsFor('Singapore').length, 7);
    expect(fakeApi.proofImageLists['singapore_pools']?.length, 7);

    // Malaysia segment remains separate
    expect(
      adminController.getProofUrlsFor('Malaysia_east_malaysia').every((u) => !u.contains('proof_sg')),
      isTrue,
    );

    // Replace index 5
    mockPicker.setMockImage(fileName: 'proof_sg_v2_6.png');
    await adminController.replaceSegmentProofAt('Singapore', 5);
    expect(adminController.getProofUrlsFor('Singapore').length, 7);
    expect(adminController.getProofUrlsFor('Singapore')[5], contains('proof_sg_v2_6.png'));

    // Delete index 1 -> remaining 6
    await adminController.deleteSegmentProofAt('Singapore', 1);
    expect(adminController.getProofUrlsFor('Singapore').length, 6);
    expect(fakeApi.proofImageLists['singapore_pools']?.length, 6);
    expect(resultsRepo.getWinningProofs().first['proofUrls'], hasLength(6));
  });

  testWidgets('Admin screens render all 7+ preview tiles (#1..#7) with add/replace/delete controls', (tester) async {
    mockPicker.setMockImages(_makeMockImages('adm_follow', 7));
    await adminController.addFollowImages('Malaysia_mpt');
    adminController.setFollowMalaysiaSegment('mpt');

    tester.view.physicalSize = const Size(1000, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: AdminWeeklyMonthlyFollowScreen(controller: adminController),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('7 Images Uploaded (7+ supported)'), findsOneWidget);
    for (int i = 1; i <= 7; i++) {
      expect(find.text('#$i'), findsOneWidget);
    }
    expect(find.text('➕ Add Images'), findsOneWidget);
    expect(find.text('🔄 Replace Image'), findsNWidgets(7));
    expect(find.text('🗑️ Delete Image'), findsNWidgets(7));

    // Results Proof screen with 7 proofs on Singapore
    mockPicker.setMockImages(_makeMockImages('adm_proof', 7));
    await adminController.addSegmentProofImages('Singapore');
    adminController.setResultCountry('Singapore');

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: AdminResultsProofScreen(controller: adminController),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('7 Images Uploaded (7+ supported)'), findsOneWidget);
    for (int i = 1; i <= 7; i++) {
      expect(find.text('#$i'), findsOneWidget);
    }
    expect(find.text('🔄 Replace Proof'), findsNWidgets(7));
    expect(find.text('🗑️ Delete Proof'), findsNWidgets(7));
  });

  testWidgets('Mobile MonthlyFollowView & ResultProofView swipe across multiple images and open FullScreenImageViewer swipe', (tester) async {
    final testImages = List.generate(7, (i) => 'assets/images/logo.png');
    resultsRepo.setMonthlyFollowImages('Malaysia_mpt', testImages);

    final mfController = MonthlyFollowController(repository: resultsRepo);
    mfController.selectedCountry.value = 'Malaysia';
    mfController.selectedSegment.value = 'mpt';
    mfController.loadMonthlyFollowImage();
    Get.put<MonthlyFollowController>(mfController);

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const GetMaterialApp(home: MonthlyFollowView()));
    await tester.pumpAndSettle();

    expect(find.text('1 / 7'), findsOneWidget);
    expect(find.text('Swipe images'), findsOneWidget);

    // Swipe left to image 2
    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('2 / 7'), findsOneWidget);

    // Tap to open FullScreenImageViewer at image 2 of 7
    await tester.tap(find.text('Full Screen Zoom'));
    await tester.pumpAndSettle();
    expect(find.byType(FullScreenImageViewer), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(FullScreenImageViewer),
        matching: find.text('2 / 7'),
      ),
      findsOneWidget,
    );

    // Swipe in full-screen viewer -> 3 / 7
    await tester.drag(find.byType(PageView).last, const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('3 / 7'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    // Live update reflected immediately when new image added without restarting app
    resultsRepo.setMonthlyFollowImages('Malaysia_mpt', List.generate(8, (_) => 'assets/images/logo.png'));
    mfController.loadMonthlyFollowImage();
    await tester.pumpAndSettle();
    expect(find.text('2 / 8'), findsOneWidget);

    // ResultProofView multi-image gallery card
    resultsRepo.addOrUpdateProof({
      'id': 'proof-sg-multi',
      'country': 'Singapore',
      'segment': 'singapore_pools',
      'market': 'Singapore Pools',
      'date': '06 Dec 2026',
      'predicted': '9087',
      'result': '1st Prize: 9087',
      'status': '100% DIRECT HIT',
      'proofUrl': 'assets/images/logo.png',
      'proofUrls': testImages,
      'documentNames': List.generate(7, (i) => 'SG_Proof_${i + 1}.png'),
    });
    final proofController = ResultProofController(repository: resultsRepo);
    Get.put<ResultProofController>(proofController);

    await tester.pumpWidget(const GetMaterialApp(home: ResultProofView()));
    await tester.pumpAndSettle();

    expect(find.text('1 / 7'), findsOneWidget);
    expect(find.text('Swipe • Tap to Zoom'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('2 / 7'), findsOneWidget);
  });

  testWidgets('ResultProofView hides Predicted:/1st: labels and associated values across all countries while preserving images', (tester) async {
    final resultsRepo = ResultsRepository(provider: ResultsProvider());
    resultsRepo.addOrUpdateProof({
      'id': 'proof-my',
      'country': 'Malaysia',
      'segment': 'mpt',
      'market': 'Magnum / Toto / Damacai',
      'date': '06 Dec 2026',
      'predicted': 'Predicted: 9087',
      'result': '1st: 9087',
      'status': 'VERIFIED HIT',
      'proofUrl': 'assets/images/logo.png',
      'proofUrls': ['assets/images/logo.png'],
    });
    resultsRepo.addOrUpdateProof({
      'id': 'proof-in',
      'country': 'India',
      'segment': 'kerala_dear',
      'market': 'Kerala Dear',
      'date': '06 Dec 2026',
      'predicted': '372*',
      'result': '1st: 372',
      'status': 'VERIFIED HIT',
      'proofUrl': 'assets/images/logo.png',
      'proofUrls': ['assets/images/logo.png'],
    });

    final proofController = ResultProofController(repository: resultsRepo);
    Get.put<ResultProofController>(proofController);

    await tester.pumpWidget(const GetMaterialApp(home: ResultProofView()));
    await tester.pumpAndSettle();

    expect(find.textContaining('Predicted'), findsNothing);
    expect(find.textContaining('1st:'), findsNothing);
    expect(find.textContaining('9087'), findsNothing);
    expect(find.textContaining('372'), findsNothing);
    expect(find.text('Magnum / Toto / Damacai'), findsWidgets);
    expect(find.text('Kerala Dear'), findsWidgets);
  });
}
