import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/session_service.dart';
import '../../../core/widgets/country_flag.dart';

class IndiaHomeController extends GetxController {
  void goToKeralaGuessing() {
    if (Get.isRegistered<SessionService>()) {
      final session = Get.find<SessionService>();
      session.updateSelectedCountry('india');
      session.updateSelectedSegment('kerala_dear');
    }
    Get.toNamed(
      AppRoutes.keralaGuessing,
      arguments: {
        'country': 'india',
        'countryType': CountryType.india,
        'segment': 'kerala_dear',
        'segmentName': 'Kerala Dear',
      },
      preventDuplicates: false,
    );
  }
}

