import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../screens/side_menu_drawer.dart';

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
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: AppTheme.bgDarkBottom,
      appBar: appBar,
      drawer: hasDrawer
          ? (drawer ?? SideMenuDrawer(currentRoute: currentRoute ?? ''))
          : null,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: AppTheme.backgroundGradient,
            ),
          ),
          // Ambient Neon Waves
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: const NeonWavesPainter(),
              ),
            ),
          ),
          // Content
          body,
        ],
      ),
    );
  }
}

class NeonWavesPainter extends CustomPainter {
  const NeonWavesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Glowing cyan wave 1 (bottom left to bottom right swoosh)
    final path1 = Path();
    path1.moveTo(0, h * 0.88);
    path1.cubicTo(w * 0.25, h * 0.78, w * 0.6, h * 0.94, w, h * 0.82);

    final glowPaint1 = Paint()
      ..color = const Color(0xFF00E5FF).withOpacity(0.18)
      ..strokeWidth = 5.0
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final linePaint1 = Paint()
      ..color = const Color(0xFF00B0FF).withOpacity(0.4)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path1, glowPaint1);
    canvas.drawPath(path1, linePaint1);

    // Glowing cyan wave 2 (intersecting lower wave)
    final path2 = Path();
    path2.moveTo(0, h * 0.93);
    path2.cubicTo(w * 0.35, h * 0.98, w * 0.7, h * 0.80, w, h * 0.90);

    final glowPaint2 = Paint()
      ..color = const Color(0xFF0D47A1).withOpacity(0.3)
      ..strokeWidth = 6.0
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    final linePaint2 = Paint()
      ..color = const Color(0xFF00E5FF).withOpacity(0.35)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path2, glowPaint2);
    canvas.drawPath(path2, linePaint2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
