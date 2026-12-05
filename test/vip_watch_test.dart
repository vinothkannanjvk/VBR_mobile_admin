import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/routes/app_pages.dart';
import 'package:vbr/app/theme/app_theme.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/core/widgets/country_flag.dart';
import 'package:vbr/data/models/prediction_model.dart';
import 'package:vbr/data/providers/prediction_provider.dart';
import 'package:vbr/data/providers/results_provider.dart';
import 'package:vbr/data/repositories/prediction_repository.dart';
import 'package:vbr/data/repositories/results_repository.dart';
import 'package:vbr/modules/kerala_guessing/controllers/kerala_guessing_controller.dart';
import 'package:vbr/modules/kerala_guessing/views/kerala_guessing_view.dart';
import 'package:vbr/modules/monthly_follow/controllers/monthly_follow_controller.dart';
import 'package:vbr/modules/monthly_follow/views/monthly_follow_view.dart';
import 'package:vbr/modules/mpt/controllers/mpt_controller.dart';
import 'package:vbr/modules/mpt/views/mpt_view.dart';
import 'package:vbr/modules/pool/controllers/pool_controller.dart';
import 'package:vbr/modules/pool/views/pool_view.dart';
import 'package:vbr/modules/vip_watch/controllers/vip_watch_controller.dart';
import 'package:vbr/modules/vip_watch/views/vip_watch_view.dart';

void main() {
  setUp(() {
    Get.reset();
    final predProvider = PredictionProvider();
    final predRepo = PredictionRepository(provider: predProvider);
    predRepo.updatePrediction(const PredictionModel(
      id: 'mpt_malaysia',
      segment: 'mpt',
      country: CountryType.malaysia,
      countryName: 'Malaysia',
      date: '16 / 11 / 26',
      baseNumbers: ['0875', '9087'],
      todayFocus: '9087',
      numbers3D: ['087', '908'],
      extra3D: '087',
    ));
    predRepo.updatePrediction(const PredictionModel(
      id: 'daily_draw_malaysia',
      segment: 'daily_draw',
      country: CountryType.malaysia,
      countryName: 'Malaysia',
      date: '16 / 11 / 26',
      baseNumbers: ['1234', '5678'],
      todayFocus: '5678',
      numbers3D: ['567', '123'],
      extra3D: '567',
    ));
    predRepo.updatePrediction(const PredictionModel(
      id: 'east_malaysia',
      segment: 'east_malaysia',
      country: CountryType.malaysia,
      countryName: 'Malaysia',
      date: '16 / 11 / 26',
      baseNumbers: ['4321', '8765'],
      todayFocus: '4321',
      numbers3D: ['432', '876'],
      extra3D: '432',
    ));
    predRepo.updatePrediction(const PredictionModel(
      id: 'singapore_pools',
      segment: 'singapore_pools',
      country: CountryType.singapore,
      countryName: 'Singapore Pools',
      date: '16 / 11 / 26',
      baseNumbers: ['7806'],
      todayFocus: '7806',
      numbers3D: ['1'],
      extra3D: '1',
    ));
    predRepo.updatePrediction(const PredictionModel(
      id: 'kerala_dear',
      segment: 'kerala_dear',
      country: CountryType.india,
      countryName: 'India',
      date: '26 / 11 / 2026',
      baseNumbers: ['5192', '9087'],
      todayFocus: '9087',
      abcNumbers: ['192'],
    ));

    final resultsProvider = ResultsProvider();
    final resultsRepo = ResultsRepository(provider: resultsProvider);
    resultsRepo.setMonthlyFollowImage('daily_draw', 'assets/images/monthly_follow_daily_draw.jpg');
    resultsRepo.setMonthlyFollowImage('mpt', 'assets/images/monthly_follow_daily_draw.jpg');
    resultsRepo.setMonthlyFollowImage('east_malaysia', 'assets/images/monthly_follow_daily_draw.jpg');
    resultsRepo.setMonthlyFollowImage('Singapore', 'assets/images/monthly_follow_daily_draw.jpg');
    resultsRepo.setMonthlyFollowImage('singapore_pools', 'assets/images/monthly_follow_daily_draw.jpg');

    Get.put<PredictionRepository>(predRepo);
    Get.put<ResultsRepository>(resultsRepo);
    Get.put<SessionService>(SessionService());
  });

  tearDown(() {
    Get.reset();
  });

  group('VipWatchController Dynamic Resolution & Data Tests', () {
    test('Defaults to Malaysia with MPT segment and correct focus number', () {
      final controller = VipWatchController(repository: Get.find<PredictionRepository>());
      controller.onInit();

      expect(controller.selectedCountry.value, CountryType.malaysia);
      expect(controller.countryName.value, 'Malaysia');
      expect(controller.segmentDisplayName, 'Magnum, Da Ma Cai, Sports Toto, MPT');
      expect(controller.todayFocusNumber, '9087');
      expect(controller.monthlyFollowNumber, '9087');
      expect(controller.date, '16 / 11 / 26');
    });

    test('Segment changes update segmentDisplayName and todayFocusNumber dynamically', () {
      final controller = VipWatchController(repository: Get.find<PredictionRepository>());
      controller.onInit();

      controller.setSegment('daily_draw');
      expect(controller.segmentDisplayName, 'Daily Draw Grand Dragon / 9 Lotto');
      expect(controller.todayFocusNumber, '5678');

      controller.setSegment('east_malaysia');
      expect(controller.segmentDisplayName, 'Sabah 88, Sarawak, Sandakan');
      expect(controller.todayFocusNumber, '4321');

      controller.setSegment('mpt');
      expect(controller.segmentDisplayName, 'Magnum, Da Ma Cai, Sports Toto, MPT');
      expect(controller.todayFocusNumber, '9087');
    });

    test('Resolves Singapore dynamically from SessionService', () {
      final session = Get.find<SessionService>();
      session.updateSelectedCountry('singapore');

      final controller = VipWatchController(repository: Get.find<PredictionRepository>());
      controller.onInit();

      expect(controller.selectedCountry.value, CountryType.singapore);
      expect(controller.countryName.value, 'Singapore');
      expect(controller.todayFocusNumber, '7806');
      expect(controller.monthlyFollowNumber, '7806');
    });

    test('Resolves India dynamically from SessionService', () {
      final session = Get.find<SessionService>();
      session.updateSelectedCountry('india');

      final controller = VipWatchController(repository: Get.find<PredictionRepository>());
      controller.onInit();

      expect(controller.selectedCountry.value, CountryType.india);
      expect(controller.countryName.value, 'India');
      expect(controller.todayFocusNumber, '9087');
      expect(controller.monthlyFollowNumber, '9087');
    });
  });

  group('VipWatchView UI Rendering & Redesign Tests', () {
    testWidgets('Renders selected segment with bold font and attractive border, removing other segments and numbers below button', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final session = Get.find<SessionService>();
      session.updateSelectedCountry('malaysia');

      final controller = VipWatchController(repository: Get.find<PredictionRepository>());
      controller.setSegment('daily_draw');
      Get.put<VipWatchController>(controller);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const VipWatchView(),
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Verify active country pill shows Malaysia
      expect(find.text('Malaysia'), findsOneWidget);

      // Verify ONLY the selected segment name is displayed
      expect(find.text('Daily Draw Grand Dragon / 9 Lotto'), findsOneWidget);

      // Verify other two segments are removed (no segment chips)
      expect(find.text('Segment 1 • MPT'), findsNothing);
      expect(find.text('Segment 2 • Grand Dragon'), findsNothing);
      expect(find.text('Segment 3 • Sabah 88'), findsNothing);

      // Verify Date pill shows API/admin-selected date
      expect(find.text('16 / 11 / 26'), findsOneWidget);

      // Verify Today Focus Number box
      expect(find.text('Today Focus Number'), findsOneWidget);
      expect(find.text('5678'), findsOneWidget);

      // Verify Monthly Follow Number button is removed from VIP Number Watch
      expect(find.text('Monthly Follow Number  >'), findsNothing);
      expect(find.text('Monthly and Weekly Follow Number  >'), findsNothing);
      // The focus number 5678 appears in Today Focus
      expect(find.text('5678'), findsOneWidget);
    });

    testWidgets('Renders clean Singapore VIP details page', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final session = Get.find<SessionService>();
      session.updateSelectedCountry('singapore');

      final controller = VipWatchController(repository: Get.find<PredictionRepository>());
      controller.setIndiaVipNumbers(
        allBoard: '0',
        abc: '140',
        abAcBc: '10, 14, 40',
        d4: '3140',
      );
      Get.put<VipWatchController>(controller);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const VipWatchView(),
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Country pill shows Singapore
      expect(find.text('Singapore'), findsOneWidget);

      // Date pill shows API/admin-selected date
      expect(find.text('16 / 11 / 26'), findsOneWidget);

      // Today Focus Number
      expect(find.text('Today Focus Number'), findsOneWidget);
      expect(find.text('7806'), findsOneWidget);

      // Monthly Follow Number button is removed from VIP Number Watch
      expect(find.text('Monthly Follow Number  >'), findsNothing);
      expect(find.text('Monthly and Weekly Follow Number  >'), findsNothing);

      // No Malaysia chips exist
      expect(find.text('Segment 1 • MPT'), findsNothing);
    });
  });

  group('MonthlyFollowView Dynamic Image Loading Tests', () {
    testWidgets('Dynamically loads uploaded admin image based on selected segment', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final mfController = MonthlyFollowController(repository: Get.find<ResultsRepository>());
      mfController.selectedCountry.value = 'Malaysia';
      mfController.selectedSegment.value = 'daily_draw';
      mfController.segmentDisplayName.value = 'Daily Draw Grand Dragon / 9 Lotto';
      mfController.loadMonthlyFollowImage();
      Get.put<MonthlyFollowController>(mfController);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const MonthlyFollowView(),
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Header shows country and selected segment
      expect(find.text('Malaysia'), findsOneWidget);
      expect(find.text('Daily Draw Grand Dragon / 9 Lotto'), findsOneWidget);

      // Controller dynamically resolved image path
      expect(mfController.hasImage.value, isTrue);
      expect(mfController.imageUrl.value, contains('monthly_follow_daily_draw.jpg'));
    });

    test('All Malaysia and Singapore segments display exact same image used in Daily Draw Grand Dragon', () {
      final repo = Get.find<ResultsRepository>();
      final mfController = MonthlyFollowController(repository: repo);

      // 1. MPT
      mfController.selectedCountry.value = 'Malaysia';
      mfController.selectedSegment.value = 'mpt';
      mfController.loadMonthlyFollowImage();
      expect(mfController.hasImage.value, isTrue);
      expect(mfController.imageUrl.value, contains('monthly_follow_daily_draw.jpg'));

      // 2. East Malaysia
      mfController.selectedSegment.value = 'east_malaysia';
      mfController.loadMonthlyFollowImage();
      expect(mfController.hasImage.value, isTrue);
      expect(mfController.imageUrl.value, contains('monthly_follow_daily_draw.jpg'));

      // 3. Singapore Pools
      mfController.selectedCountry.value = 'Singapore';
      mfController.selectedSegment.value = 'singapore_pools';
      mfController.loadMonthlyFollowImage();
      expect(mfController.hasImage.value, isTrue);
      expect(mfController.imageUrl.value, contains('monthly_follow_daily_draw.jpg'));

      // 4. India does not load follow image
      mfController.selectedCountry.value = 'India';
      mfController.selectedSegment.value = 'kerala_dear';
      mfController.loadMonthlyFollowImage();
      expect(mfController.hasImage.value, isFalse);
    });

    test('Dynamically updates image when admin panel uploads new image', () {
      final repo = Get.find<ResultsRepository>();
      repo.setMonthlyFollowImage('Malaysia_mpt', 'assets/images/custom_mpt_image.jpg');

      final mfController = MonthlyFollowController(repository: repo);
      mfController.selectedCountry.value = 'Malaysia';
      mfController.selectedSegment.value = 'mpt';
      mfController.loadMonthlyFollowImage();

      expect(mfController.hasImage.value, isTrue);
      expect(mfController.imageUrl.value, 'assets/images/custom_mpt_image.jpg');
    });

    test('Segment state propagates seamlessly through SessionService to MonthlyFollowController', () {
      final session = Get.find<SessionService>();
      session.updateSelectedCountry('malaysia');
      session.updateSelectedSegment('daily_draw');

      final mfController = MonthlyFollowController(repository: Get.find<ResultsRepository>());
      mfController.onInit();

      expect(mfController.selectedSegment.value, 'daily_draw');
      expect(mfController.segmentDisplayName.value, 'Daily Draw Grand Dragon / 9 Lotto');
      expect(mfController.hasImage.value, isTrue);
    });
  });

  group('Monthly and Weekly Follow Number Button on Prediction Screens Tests', () {
    testWidgets('MptView renders Monthly and Weekly Follow Number button directly below VIP button', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = MptController(repository: Get.find<PredictionRepository>());
      Get.put<MptController>(controller);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const MptView(),
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('VIP Number Watch'), findsOneWidget);
      expect(find.text('Monthly and Weekly Follow Number  >'), findsOneWidget);

      final vipFinder = find.text('VIP Number Watch');
      final mfFinder = find.text('Monthly and Weekly Follow Number  >');
      final vipY = tester.getBottomLeft(vipFinder).dy;
      final mfY = tester.getTopLeft(mfFinder).dy;
      expect(mfY, greaterThan(vipY));
    });

    testWidgets('PoolView renders Monthly and Weekly Follow Number button directly below VIP button', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = PoolController(repository: Get.find<PredictionRepository>());
      Get.put<PoolController>(controller);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const PoolView(),
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('VIP Number Watch'), findsOneWidget);
      expect(find.text('Monthly and Weekly Follow Number  >'), findsOneWidget);

      final vipFinder = find.text('VIP Number Watch');
      final mfFinder = find.text('Monthly and Weekly Follow Number  >');
      final vipY = tester.getBottomLeft(vipFinder).dy;
      final mfY = tester.getTopLeft(mfFinder).dy;
      expect(mfY, greaterThan(vipY));
    });

    testWidgets('KeralaGuessingView does not render Monthly Follow button (completely removed for India)', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = KeralaGuessingController(repository: Get.find<PredictionRepository>());
      Get.put<KeralaGuessingController>(controller);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const KeralaGuessingView(),
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('VIP Number Watch'), findsOneWidget);
      expect(find.text('Monthly Follow Number  >'), findsNothing);
      expect(find.text('Monthly and Weekly Follow Number  >'), findsNothing);
    });

    testWidgets('MptView renders 3D Number section and dynamically updates for all Malaysia segments', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = MptController(repository: Get.find<PredictionRepository>());
      Get.put<MptController>(controller);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const MptView(),
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // 1. Segment 1 (MPT)
      expect(find.text('3D'), findsOneWidget);
      expect(find.text('087'), findsOneWidget);

      // Verify layout positioning: 3D section is above 4D Base Number box
      final text3DFinder = find.text('087');
      final baseNumbersFinder = find.text('4D Base Number');
      expect(tester.getBottomLeft(text3DFinder).dy, lessThan(tester.getTopLeft(baseNumbersFinder).dy));

      // 2. Switch to Segment 2 (Daily Draw)
      controller.setSegment('daily_draw');
      await tester.pumpAndSettle();
      expect(controller.number3D, '567');
      expect(find.text('567'), findsOneWidget);

      // 3. Switch to Segment 3 (East Malaysia)
      controller.setSegment('east_malaysia');
      await tester.pumpAndSettle();
      expect(controller.number3D, '432');
      expect(find.text('432'), findsOneWidget);
    });

    testWidgets('VipWatchView renders exact India VIP Number page layout and removes Monthly Follow button', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final session = Get.find<SessionService>();
      session.updateSelectedCountry('india');

      final controller = VipWatchController(repository: Get.find<PredictionRepository>());
      controller.setIndiaVipNumbers(
        allBoard: '0',
        abc: '140',
        abAcBc: '10, 14, 40',
        d4: '3140',
      );
      Get.put<VipWatchController>(controller);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.darkTheme,
          home: const VipWatchView(),
          getPages: AppPages.routes,
        ),
      );
      await tester.pumpAndSettle();

      // Top shield badge & titles
      expect(find.text('VIP'), findsWidgets);
      expect(find.text("Exclusive VIP Numbers\nfor Today's Draw"), findsOneWidget);
      expect(find.text('Special Formula Predictions'), findsOneWidget);

      // Date pill
      expect(find.text(controller.indiaVipDate), findsOneWidget);

      // Dear and Kerala card
      expect(find.text('Dear and Kerala'), findsOneWidget);
      expect(find.text('All show match'), findsOneWidget);

      // 4 Grid Boxes
      expect(find.text('All Board'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);

      expect(find.text('ABC'), findsOneWidget);
      expect(find.text('140'), findsOneWidget);

      expect(find.text('AB / AC / BC'), findsOneWidget);
      expect(find.text('10, 14, 40'), findsOneWidget);

      expect(find.text('4D'), findsOneWidget);
      expect(find.text('3140'), findsOneWidget);

      // Verify Monthly Follow Number button is completely removed on India VIP page
      expect(find.text('Monthly Follow Number  >'), findsNothing);
    });
  });
}
