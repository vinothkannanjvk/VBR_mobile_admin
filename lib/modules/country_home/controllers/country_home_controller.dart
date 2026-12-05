import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/session_service.dart';
import '../../../core/widgets/country_flag.dart';

class CountryHomeController extends GetxController {
  String _segmentDisplayName(String segment) {
    switch (segment) {
      case 'daily_draw':
        return 'Daily Draw Grand Dragon / 9 Lotto';
      case 'east_malaysia':
        return 'Sabah 88, Sarawak, Sandakan';
      case 'mpt':
      default:
        return 'Magnum, Da Ma Cai, Sports Toto, MPT';
    }
  }

  void goToMpt([String segment = 'mpt']) {
    if (Get.isRegistered<SessionService>()) {
      final session = Get.find<SessionService>();
      session.updateSelectedCountry('malaysia');
      session.updateSelectedSegment(segment);
    }
    Get.toNamed(
      AppRoutes.mpt,
      arguments: {
        'country': 'malaysia',
        'countryType': CountryType.malaysia,
        'segment': segment,
        'segmentName': _segmentDisplayName(segment),
      },
      preventDuplicates: false,
    );
  }
}

