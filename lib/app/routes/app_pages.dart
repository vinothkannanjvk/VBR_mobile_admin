import 'package:get/get.dart';
import '../../modules/about_us/bindings/about_us_binding.dart';
import '../../modules/about_us/views/about_us_view.dart';
import '../../modules/auth/bindings/auth_binding.dart';
import '../../modules/auth/views/forgot_password_view.dart';
import '../../modules/auth/views/login_view.dart';
import '../../modules/auth/views/signup_view.dart';
import '../../modules/country_home/bindings/country_home_binding.dart';
import '../../modules/country_home/views/country_home_view.dart';
import '../../modules/india_home/bindings/india_home_binding.dart';
import '../../modules/india_home/views/india_home_view.dart';
import '../../modules/kerala_guessing/bindings/kerala_guessing_binding.dart';
import '../../modules/kerala_guessing/views/kerala_guessing_view.dart';
import '../../modules/logout/bindings/logout_binding.dart';
import '../../modules/logout/views/logout_view.dart';
import '../../modules/monthly_follow/bindings/monthly_follow_binding.dart';
import '../../modules/monthly_follow/views/monthly_follow_view.dart';
import '../../modules/mpt/bindings/mpt_binding.dart';
import '../../modules/mpt/views/mpt_view.dart';
import '../../modules/notifications/bindings/notifications_binding.dart';
import '../../modules/notifications/views/notifications_view.dart';
import '../../modules/pool/bindings/pool_binding.dart';
import '../../modules/pool/views/pool_view.dart';
import '../../modules/privacy/bindings/privacy_binding.dart';
import '../../modules/privacy/views/privacy_view.dart';
import '../../modules/result_proof/bindings/result_proof_binding.dart';
import '../../modules/result_proof/views/result_proof_view.dart';
import '../../modules/results_history/bindings/results_history_binding.dart';
import '../../modules/results_history/views/results_history_view.dart';
import '../../modules/select_country/bindings/select_country_binding.dart';
import '../../modules/select_country/views/select_country_view.dart';
import '../../modules/settings/bindings/settings_binding.dart';
import '../../modules/settings/views/settings_view.dart';
import '../../modules/side_menu/bindings/side_menu_binding.dart';
import '../../modules/side_menu/views/side_menu_view.dart';
import '../../modules/splash/bindings/splash_binding.dart';
import '../../modules/splash/views/splash_view.dart';
import '../../modules/terms/bindings/terms_binding.dart';
import '../../modules/terms/views/terms_view.dart';
import '../../modules/vip_watch/bindings/vip_watch_binding.dart';
import '../../modules/vip_watch/views/vip_watch_view.dart';
import '../../modules/welcome/bindings/welcome_binding.dart';
import '../../modules/welcome/views/welcome_view.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static const initial = AppRoutes.splash;
  // ignore: constant_identifier_names
  static const INITIAL = AppRoutes.splash;

  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.welcome,
      page: () => const WelcomeView(),
      binding: WelcomeBinding(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.signup,
      page: () => const SignupView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.selectCountry,
      page: () => const SelectCountryView(),
      binding: SelectCountryBinding(),
    ),
    GetPage(
      name: AppRoutes.countryHome,
      page: () => const CountryHomeView(),
      binding: CountryHomeBinding(),
    ),
    GetPage(
      name: AppRoutes.mpt,
      page: () => const MptView(),
      binding: MptBinding(),
    ),
    GetPage(
      name: AppRoutes.pool,
      page: () => const PoolView(),
      binding: PoolBinding(),
    ),
    GetPage(
      name: AppRoutes.indiaHome,
      page: () => const IndiaHomeView(),
      binding: IndiaHomeBinding(),
    ),
    GetPage(
      name: AppRoutes.keralaGuessing,
      page: () => const KeralaGuessingView(),
      binding: KeralaGuessingBinding(),
    ),
    GetPage(
      name: AppRoutes.resultsLatest,
      page: () => const ResultsHistoryView(),
      binding: ResultsHistoryBinding(),
      arguments: 0,
    ),
    GetPage(
      name: AppRoutes.resultsAll,
      page: () => const ResultsHistoryView(),
      binding: ResultsHistoryBinding(),
      arguments: 1,
    ),
    GetPage(
      name: AppRoutes.vipWatch,
      page: () => const VipWatchView(),
      binding: VipWatchBinding(),
    ),
    GetPage(
      name: AppRoutes.monthlyFollow,
      page: () => const MonthlyFollowView(),
      binding: MonthlyFollowBinding(),
    ),
    GetPage(
      name: AppRoutes.sideMenu,
      page: () => const SideMenuView(),
      binding: SideMenuBinding(),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsView(),
      binding: NotificationsBinding(),
    ),
    GetPage(
      name: AppRoutes.aboutUs,
      page: () => const AboutUsView(),
      binding: AboutUsBinding(),
    ),
    GetPage(
      name: AppRoutes.terms,
      page: () => const TermsView(),
      binding: TermsBinding(),
    ),
    GetPage(
      name: AppRoutes.privacy,
      page: () => const PrivacyView(),
      binding: PrivacyBinding(),
    ),
    GetPage(
      name: AppRoutes.logout,
      page: () => const LogoutView(),
      binding: LogoutBinding(),
    ),
    GetPage(
      name: AppRoutes.resultProof,
      page: () => const ResultProofView(),
      binding: ResultProofBinding(),
    ),
  ];
}
