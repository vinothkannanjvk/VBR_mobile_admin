import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../widgets/disclaimer_dialog.dart';

class WelcomeController extends GetxController {
  /// Displays the 18+ Disclaimer popup modal.
  void showDisclaimerDialog() {
    Get.dialog(
      DisclaimerDialog(
        onAgree: onAgreeDisclaimer,
        onCancel: onCancelDisclaimer,
      ),
      barrierDismissible: false,
    );
  }

  /// Navigates to the next screen only when user clicks "I Agree & Continue".
  void onAgreeDisclaimer() {
    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
    Get.toNamed(AppRoutes.login);
  }

  /// Closes the popup and remains on the current screen when user clicks "Cancel".
  void onCancelDisclaimer() {
    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
  }

  /// Called when user clicks "LET'S GO! >>"
  void onLetsGoPressed() {
    showDisclaimerDialog();
  }

  /// Retained for backward-compatibility; displays disclaimer before proceeding
  void goToLogin() {
    showDisclaimerDialog();
  }

  void goToSelectCountry() {
    showDisclaimerDialog();
  }

  void goBack() {
    Get.offNamed(AppRoutes.splash);
  }
}
