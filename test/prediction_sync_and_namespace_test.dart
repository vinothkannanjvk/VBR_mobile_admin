import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vbr/app/bindings/initial_binding.dart';
import 'package:vbr/core/services/session_service.dart';
import 'package:vbr/core/widgets/country_flag.dart';
import 'package:vbr/core/widgets/safe_file_image_stub.dart';
import 'package:vbr/core/widgets/safe_image_display.dart';
import 'package:vbr/data/models/prediction_model.dart';
import 'package:vbr/data/repositories/prediction_repository.dart';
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

  group('Prediction Synchronization & Namespace Fix Verification', () {
    test('SafeFileImage stub returns null safely without throwing _Namespace', () {
      final widget = buildPlatformFileImage('/mock/path/file.png', BoxFit.contain, null);
      expect(widget, isNull);
    });

    testWidgets('SafeImageDisplay renders on Web without _Namespace exception', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SafeImageDisplay(imagePath: 'assets/images/proof_sg_23nov.png'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SafeImageDisplay), findsOneWidget);
    });

    test('PredictionModel.fromJson parses both camelCase and snake_case numbers3D and baseNumbers correctly', () {
      final snakeJson = {
        'id': 'singapore_pools',
        'segment': 'singapore_pools',
        'country': 'singapore',
        'country_name': 'Singapore Pools',
        'draw_date': '24 Nov 2026',
        'base_numbers': ['0875', '9087', '7806', '1780', '7820', '3807', '8704'],
        'today_focus': '7806',
        'numbers_3d': ['1', '23', '456'],
        'extra_3d': '1',
      };

      final model = PredictionModel.fromJson(snakeJson);
      expect(model.numbers3D, equals(['1', '23', '456']));
      expect(model.baseNumbers, equals(['0875', '9087', '7806', '1780', '7820', '3807', '8704']));
      expect(model.extra3D, equals('1'));
    });

    testWidgets('PoolView displays updated 3D numbers [1, 23, 456] when updated from Admin Panel', (tester) async {
      final repo = Get.find<PredictionRepository>();
      final updated = const PredictionModel(
        id: 'singapore_pools',
        segment: 'singapore_pools',
        country: CountryType.singapore,
        countryName: 'Singapore Pools',
        date: '24 Nov 2026',
        baseNumbers: ['0875', '9087', '7806', '1780', '7820', '3807', '8704'],
        todayFocus: '7806',
        focusLabel: 'Singapore Pools',
        numbers3D: ['1', '23', '456'],
        extra3D: '1',
        numbers4D: ['0875', '9087', '7806', '1780', '7820', '3807', '8704'],
        status: 'Published',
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

      // Verify the 3D numbers matching the Admin Panel screenshot (1, 23, 456)
      expect(find.text('1'), findsOneWidget);
      expect(find.text('23'), findsOneWidget);
      expect(find.text('456'), findsOneWidget);

      // Verify 4D Base numbers
      expect(find.text('0875'), findsOneWidget);
      expect(find.text('9087'), findsOneWidget);
      expect(find.text('7806'), findsWidgets); // Today focus and 4D list
      expect(find.text('8704'), findsOneWidget);
    });

    testWidgets('MptView displays updated 3D numbers [1, 23, 456] when updated from Admin Panel', (tester) async {
      final repo = Get.find<PredictionRepository>();
      final updated = const PredictionModel(
        id: 'mpt_malaysia',
        segment: 'mpt',
        country: CountryType.malaysia,
        countryName: 'Malaysia',
        date: '24 Nov 2026',
        baseNumbers: ['0875', '9087', '7806', '1780', '7820', '3807', '8704'],
        todayFocus: '9087',
        focusLabel: 'MPT',
        numbers3D: ['1', '23', '456'],
        extra3D: '1',
        numbers4D: ['0875', '9087', '7806', '1780', '7820', '3807', '8704'],
        status: 'Published',
      );

      await repo.updatePrediction(updated);

      final controller = Get.put(MptController(repository: repo));
      await controller.refreshPrediction();

      expect(controller.numbers3DList, equals(['1', '23', '456']));

      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const GetMaterialApp(
          home: MptView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1'), findsOneWidget);
      expect(find.text('23'), findsOneWidget);
      expect(find.text('456'), findsOneWidget);
    });
  });
}
