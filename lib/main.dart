import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'app/bindings/admin_initial_binding.dart';
import 'app/bindings/initial_binding.dart';
import 'app/routes/admin_pages.dart';
import 'app/routes/app_pages.dart';
import 'app/theme/app_colors.dart';
import 'app/theme/app_theme.dart';
import 'core/services/ad_service.dart';
import 'core/services/api_service.dart';
import 'core/services/push_notification_service.dart';
import 'core/services/session_service.dart';
import 'core/widgets/app_banner_ad_widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Mobile device system UI setup (status bar, navigation bar) & AdMob
  if (!kIsWeb) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.bgDarkBottom,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    // Pre-hydrate persisted mobile session before building UI so launch
    // transitions cleanly without any Login flash.
    final sessionService = Get.put<SessionService>(SessionService(), permanent: true);
    await sessionService.restoreSession();

    // Register API service & initialize Firebase Cloud Messaging push notifications
    Get.put<IApiService>(ApiService(), permanent: true);
    final pushService = Get.put<PushNotificationService>(
      PushNotificationService(),
      permanent: true,
    );
    await pushService.initialize();

    // Initialize Google Mobile Ads SDK for native mobile devices via shared idempotent initializer
    await AdService.ensureSdkInitialized();
  }

  // Automatic platform detection:
  // Web (Chrome, Safari, etc.) -> VbrAdminApp
  // Native Mobile (Android Emulator, iOS Simulator, Physical Devices) -> VbrMobileApp
  runApp(const VbrApp());
}

/// Root widget that automatically detects platform using `kIsWeb`
/// and loads either the Mobile Application or the Admin Panel Application.
class VbrApp extends StatelessWidget {
  final bool? isWebOverride; // Optional override for unit/widget testing
  final String? initialRoute;

  const VbrApp({
    super.key,
    this.isWebOverride,
    this.initialRoute,
  });

  @override
  Widget build(BuildContext context) {
    final isWeb = isWebOverride ?? kIsWeb;

    if (isWeb) {
      // 🖥️ WEB BROWSER: Display ONLY the Admin Panel Application
      return VbrAdminApp(initialRoute: initialRoute);
    } else {
      // 📱 NATIVE MOBILE: Display ONLY the Mobile Application
      return VbrMobileApp(initialRoute: initialRoute);
    }
  }
}

/// Dedicated Admin Panel Application for Web Browsers (Chrome, Safari, etc.)
class VbrAdminApp extends StatelessWidget {
  final String? initialRoute;

  const VbrAdminApp({super.key, this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'VBR Admin Panel',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialBinding: AdminInitialBinding(),
      initialRoute: initialRoute ?? AdminPages.INITIAL,
      getPages: AdminPages.routes,
      defaultTransition: Transition.fade,
      transitionDuration: const Duration(milliseconds: 200),
    );
  }
}

/// Dedicated Mobile Application for Android & iOS (Emulators, Simulators, Physical Devices)
class VbrMobileApp extends StatelessWidget {
  final String? initialRoute;

  const VbrMobileApp({super.key, this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'VBR - 3D & 4D Prediction Analyst',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialBinding: InitialBinding(),
      initialRoute: initialRoute ?? AppPages.INITIAL,
      getPages: AppPages.routes,
      navigatorObservers: [appBannerRouteObserver],
      defaultTransition: Transition.cupertino,
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}
