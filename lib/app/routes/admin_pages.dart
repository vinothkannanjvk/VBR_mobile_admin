import 'package:get/get.dart';
import '../../modules/admin/auth/bindings/admin_login_binding.dart';
import '../../modules/admin/auth/views/admin_login_view.dart';
import '../../modules/admin/bindings/admin_binding.dart';
import '../../modules/admin/views/admin_panel_view.dart';
import 'admin_routes.dart';

class AdminPages {
  AdminPages._();

  static const initial = AdminRoutes.login;
  // ignore: constant_identifier_names
  static const INITIAL = AdminRoutes.login;

  static final routes = [
    GetPage(
      name: AdminRoutes.login,
      page: () => const AdminLoginView(),
      binding: AdminLoginBinding(),
    ),
    GetPage(
      name: AdminRoutes.panel,
      page: () => const AdminPanelView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AdminRoutes.dashboard,
      page: () => const AdminPanelView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AdminRoutes.predictions,
      page: () => const AdminPanelView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AdminRoutes.vipNumbers,
      page: () => const AdminPanelView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AdminRoutes.resultsProof,
      page: () => const AdminPanelView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AdminRoutes.notifications,
      page: () => const AdminPanelView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AdminRoutes.appContent,
      page: () => const AdminPanelView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AdminRoutes.settings,
      page: () => const AdminPanelView(),
      binding: AdminBinding(),
    ),
  ];
}
