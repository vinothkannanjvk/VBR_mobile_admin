import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/bindings/initial_binding.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/core/widgets/country_flag.dart';
import 'package:vbr/data/models/prediction_model.dart';
import 'package:vbr/data/repositories/prediction_repository.dart';
import 'package:vbr/modules/kerala_guessing/controllers/kerala_guessing_controller.dart';
import 'package:vbr/modules/kerala_guessing/views/kerala_guessing_view.dart';
import 'package:vbr/modules/mpt/controllers/mpt_controller.dart';
import 'package:vbr/modules/mpt/views/mpt_view.dart';
import 'package:vbr/modules/pool/controllers/pool_controller.dart';
import 'package:vbr/modules/pool/views/pool_view.dart';

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;
    InitialBinding().dependencies();
    if (!Get.isRegistered<SessionService>()) {
      Get.put(SessionService());
    }
  });

  tearDown(() {
    Get.reset();
  });

  group('Prediction Multiple Numbers Display Tests', () {
    test('PredictionModel.fromJson correctly parses multiple 3D and 4D numbers and preserves leading zeros', () {
      final json = {
        'id': 'mpt_malaysia',
        'segment': 'mpt',
        'country': 'malaysia',
        'countryName': 'Malaysia',
        'date': '29 Nov 2026',
        'baseNumbers': ['0875', '9087', '7806', '1780', '7820', '3807', '8704'],
        'todayFocus': '9087',
        'focusLabel': 'MPT',
        'numbers3D': ['1', '23', '456'],
        'extra3D': '1',
        'status': 'Published',
      };

      final model = PredictionModel.fromJson(json);
      expect(model.numbers3D, equals(['1', '23', '456']));
      expect(model.baseNumbers, equals(['0875', '9087', '7806', '1780', '7820', '3807', '8704']));
      expect(model.baseNumbers.first, equals('0875')); // leading zero preserved
    });

    test('MptController exposes complete numbers3DList and baseNumbersList matching Admin screenshot', () async {
      final repo = Get.find<PredictionRepository>();
      final updated = const PredictionModel(
        id: 'mpt_malaysia',
        segment: 'mpt',
        country: CountryType.malaysia,
        countryName: 'Malaysia',
        date: '29 Nov 2026',
        baseNumbers: ['0875', '9087', '7806', '1780', '7820', '3807', '8704'],
        todayFocus: '9087',
        focusLabel: 'MPT',
        numbers3D: ['1', '23', '456'],
        extra3D: '1',
      );
      await repo.updatePrediction(updated);

      final controller = Get.put(MptController(repository: repo));
      await controller.refreshPrediction();

      expect(controller.numbers3DList, equals(['1', '23', '456']));
      expect(controller.baseNumbersList, equals(['0875', '9087', '7806', '1780', '7820', '3807', '8704']));
    });

    testWidgets('MptView renders ALL 3D prediction numbers (1, 23, 456) and ALL 4D numbers without accessing only first index', (tester) async {
      final repo = Get.find<PredictionRepository>();
      final updated = const PredictionModel(
        id: 'mpt_malaysia',
        segment: 'mpt',
        country: CountryType.malaysia,
        countryName: 'Malaysia',
        date: '29 Nov 2026',
        baseNumbers: ['0875', '9087', '7806', '1780', '7820', '3807', '8704'],
        todayFocus: '9087',
        focusLabel: 'MPT',
        numbers3D: ['1', '23', '456'],
        extra3D: '1',
      );
      await repo.updatePrediction(updated);

      Get.put(MptController(repository: repo));

      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const GetMaterialApp(
          home: MptView(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify all 3 3D numbers are visible on screen
      expect(find.text('1'), findsOneWidget);
      expect(find.text('23'), findsOneWidget);
      expect(find.text('456'), findsOneWidget);

      // Verify all 7 4D numbers are visible on screen
      expect(find.text('0875'), findsOneWidget);
      expect(find.text('9087'), findsWidgets); // Today focus and 4D list
      expect(find.text('7806'), findsOneWidget);
      expect(find.text('1780'), findsOneWidget);
      expect(find.text('7820'), findsOneWidget);
      expect(find.text('3807'), findsOneWidget);
      expect(find.text('8704'), findsOneWidget);
    });

    testWidgets('PoolView renders ALL 3D prediction numbers and ALL 4D numbers', (tester) async {
      final repo = Get.find<PredictionRepository>();
      final updated = const PredictionModel(
        id: 'singapore_pools',
        segment: 'singapore_pools',
        country: CountryType.singapore,
        countryName: 'Singapore Pools',
        date: '29 Nov 2026',
        baseNumbers: ['0875', '9087', '7806', '1780'],
        todayFocus: '7806',
        focusLabel: 'Singapore Pools',
        numbers3D: ['087', '908', '780'],
        extra3D: '087',
      );
      await repo.updatePrediction(updated);

      Get.put(PoolController(repository: repo));

      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const GetMaterialApp(
          home: PoolView(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify all 3D numbers
      expect(find.text('087'), findsOneWidget);
      expect(find.text('908'), findsOneWidget);
      expect(find.text('780'), findsOneWidget);

      // Verify all 4D numbers
      expect(find.text('0875'), findsOneWidget);
      expect(find.text('1780'), findsOneWidget);
    });

    testWidgets('PoolView renders updated Admin predictions (1, 23, 456) matching screenshot', (tester) async {
      final repo = Get.find<PredictionRepository>();
      final updated = const PredictionModel(
        id: 'singapore_pools',
        segment: 'singapore_pools',
        country: CountryType.singapore,
        countryName: 'Singapore Pools',
        date: '30 Nov 2026',
        baseNumbers: ['0875', '9087', '7806', '1780', '7820', '3807', '8704'],
        todayFocus: '7806',
        focusLabel: 'Singapore Pools',
        numbers3D: ['1', '23', '456'],
        extra3D: '1',
      );
      await repo.updatePrediction(updated);

      final controller = Get.put(PoolController(repository: repo));
      await controller.refreshPrediction();

      expect(controller.numbers3DList, equals(['1', '23', '456']));
      expect(controller.baseNumbersList, equals(['0875', '9087', '7806', '1780', '7820', '3807', '8704']));

      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const GetMaterialApp(
          home: PoolView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1'), findsOneWidget);
      expect(find.text('23'), findsOneWidget);
      expect(find.text('456'), findsOneWidget);
      expect(find.text('0875'), findsOneWidget);
      expect(find.text('9087'), findsWidgets);
      expect(find.text('8704'), findsOneWidget);
    });

    testWidgets('KeralaGuessingView renders ALL ABC and 4D numbers dynamically', (tester) async {
      final repo = Get.find<PredictionRepository>();
      final updated = const PredictionModel(
        id: 'kerala_dear',
        segment: 'kerala_dear',
        country: CountryType.india,
        countryName: 'India',
        date: '29 Nov 2026',
        baseNumbers: ['5192', '9087', '3614', '8835', '7788'],
        todayFocus: '9087',
        focusLabel: 'Kerala Dear',
        abcNumbers: ['192', '087', '614', '835', '788'],
        numbers4D: ['5192', '9087', '3614', '8835', '7788'],
      );
      await repo.updatePrediction(updated);

      Get.put(KeralaGuessingController(repository: repo));

      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const GetMaterialApp(
          home: KeralaGuessingView(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify all ABC numbers
      expect(find.text('192'), findsOneWidget);
      expect(find.text('087'), findsOneWidget);
      expect(find.text('614'), findsOneWidget);
      expect(find.text('835'), findsOneWidget);
      expect(find.text('788'), findsOneWidget);

      // Verify all 4D numbers
      expect(find.text('5192'), findsOneWidget);
      expect(find.text('3614'), findsOneWidget);
      expect(find.text('8835'), findsOneWidget);
      expect(find.text('7788'), findsOneWidget);
    });
  });
}
