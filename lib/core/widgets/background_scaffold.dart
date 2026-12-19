import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/theme/app_colors.dart';
import '../../modules/side_menu/views/side_menu_view.dart';
import '../services/session_service.dart';
import 'app_banner_ad_widget.dart';

class BackgroundScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? drawer;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final bool resizeToAvoidBottomInset;
  final GlobalKey<ScaffoldState>? scaffoldKey;
  final bool hasDrawer;
  final String? currentRoute;
  final bool showBottomBannerAd;

  const BackgroundScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.drawer,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.resizeToAvoidBottomInset = true,
    this.scaffoldKey,
    this.hasDrawer = true,
    this.currentRoute,
    this.showBottomBannerAd = false,
  });

  @override
  Widget build(BuildContext context) {
    if (hasDrawer && Get.isRegistered<SessionService>()) {
      final session = Get.find<SessionService>();
      return Obx(() => _buildScaffold(context, allowDrawer: session.isLoggedIn.value));
    }
    return _buildScaffold(context, allowDrawer: false);
  }

  Widget _buildScaffold(BuildContext context, {required bool allowDrawer}) {
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: AppColors.bgDarkBottom,
      appBar: appBar,
      drawer: (hasDrawer && allowDrawer)
          ? (drawer ?? SideMenuView(isDrawer: true, currentRoute: currentRoute ?? Get.currentRoute))
          : null,
      bottomNavigationBar: bottomNavigationBar ??
          (showBottomBannerAd
              ? const SafeArea(
                  top: false,
                  child: AppBannerAdWidget(
                    margin: EdgeInsets.only(bottom: 4),
                  ),
                )
              : null),
      floatingActionButton: floatingActionButton,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.backgroundGradient,
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: NeonWavesPainter(),
              ),
            ),
          ),
          body,
        ],
      ),
    );
  }
}

class NeonWavesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Cyan glowing wave 1
    final path1 = Path();
    path1.moveTo(0, h * 0.88);
    path1.cubicTo(w * 0.25, h * 0.78, w * 0.6, h * 0.94, w, h * 0.82);

    final glowPaint1 = Paint()
      ..color = AppColors.cyanNeon.withOpacity(0.18)
      ..strokeWidth = 5.0
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final linePaint1 = Paint()
      ..color = const Color(0xFF00B0FF).withOpacity(0.4)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path1, glowPaint1);
    canvas.drawPath(path1, linePaint1);

    // Cyan glowing wave 2
    final path2 = Path();
    path2.moveTo(0, h * 0.93);
    path2.cubicTo(w * 0.35, h * 0.98, w * 0.7, h * 0.80, w, h * 0.90);

    final glowPaint2 = Paint()
      ..color = AppColors.blueDark.withOpacity(0.3)
      ..strokeWidth = 6.0
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    final linePaint2 = Paint()
      ..color = AppColors.cyanNeon.withOpacity(0.35)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path2, glowPaint2);
    canvas.drawPath(path2, linePaint2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
