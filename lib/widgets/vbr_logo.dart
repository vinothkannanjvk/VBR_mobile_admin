import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class VbrLogo extends StatelessWidget {
  final double size; // Base scale: 1.0 for standard, 1.8 for splash, 0.7 for appbar
  final bool showSubtitle;
  final bool isHorizontal;

  const VbrLogo({
    super.key,
    this.size = 1.0,
    this.showSubtitle = true,
    this.isHorizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    final vbrFontSize = 24.0 * size;
    final subtitleFontSize = 8.5 * size;

    final logoGraphic = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF9C4), Color(0xFFFFD54F), Color(0xFFFF9800)],
          ).createShader(bounds),
          child: Text(
            'VBR',
            style: GoogleFonts.rajdhani(
              fontSize: vbrFontSize,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: 1.5,
              color: Colors.white,
            ),
          ),
        ),
        SizedBox(width: 4.0 * size),
        CustomPaint(
          size: Size(18.0 * size, 18.0 * size),
          painter: _ChartArrowPainter(),
        ),
      ],
    );

    if (isHorizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          logoGraphic,
          if (showSubtitle) ...[
            SizedBox(width: 6.0 * size),
            Text(
              '3D & 4D Prediction Analyst',
              style: GoogleFonts.poppins(
                fontSize: subtitleFontSize,
                fontWeight: FontWeight.w600,
                color: AppTheme.goldLight,
              ),
            ),
          ],
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        logoGraphic,
        if (showSubtitle) ...[
          SizedBox(height: 1.5 * size),
          Text(
            '3D & 4D Prediction Analyst',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: subtitleFontSize,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              color: AppTheme.goldLight,
              shadows: [
                Shadow(
                  color: AppTheme.goldPrimary.withOpacity(0.4),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ChartArrowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final goldPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [Color(0xFFFFA000), Color(0xFFFFE082)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    // Draw 3 ascending bars
    final barW = size.width * 0.22;
    final spacing = size.width * 0.08;

    // Bar 1 (Short)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, size.height * 0.55, barW, size.height * 0.45),
        const Radius.circular(1.5),
      ),
      goldPaint,
    );

    // Bar 2 (Medium)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(barW + spacing, size.height * 0.35, barW, size.height * 0.65),
        const Radius.circular(1.5),
      ),
      goldPaint,
    );

    // Bar 3 (Tall)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH((barW + spacing) * 2, size.height * 0.15, barW, size.height * 0.85),
        const Radius.circular(1.5),
      ),
      goldPaint,
    );

    // Upward arrow
    final arrowPaint = Paint()
      ..color = const Color(0xFFFFE57F)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(0, size.height * 0.6);
    path.lineTo(size.width * 0.6, size.height * 0.25);
    path.lineTo(size.width * 0.95, size.height * 0.05);

    canvas.drawPath(path, arrowPaint);

    // Arrow head
    final headPath = Path();
    headPath.moveTo(size.width * 0.65, size.height * 0.05);
    headPath.lineTo(size.width * 0.95, size.height * 0.05);
    headPath.lineTo(size.width * 0.95, size.height * 0.35);

    canvas.drawPath(headPath, arrowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

