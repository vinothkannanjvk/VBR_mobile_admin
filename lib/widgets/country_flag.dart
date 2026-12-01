import 'dart:math';
import 'package:flutter/material.dart';

enum CountryType { malaysia, singapore, india }

class CountryFlagBadge extends StatelessWidget {
  final CountryType country;
  final double size;
  final bool hasBorder;
  final Color borderColor;

  const CountryFlagBadge({
    super.key,
    required this.country,
    this.size = 28.0,
    this.hasBorder = true,
    this.borderColor = const Color(0xFFFFD54F),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: hasBorder
            ? Border.all(color: borderColor, width: size > 40 ? 2.0 : 1.2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: CustomPaint(
          size: Size(size, size),
          painter: _FlagPainter(country),
        ),
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  final CountryType country;

  _FlagPainter(this.country);

  @override
  void paint(Canvas canvas, Size size) {
    switch (country) {
      case CountryType.malaysia:
        _drawMalaysiaFlag(canvas, size);
        break;
      case CountryType.singapore:
        _drawSingaporeFlag(canvas, size);
        break;
      case CountryType.india:
        _drawIndiaFlag(canvas, size);
        break;
    }
  }

  void _drawMalaysiaFlag(Canvas canvas, Size size) {
    // 14 alternating red & white horizontal stripes
    final stripeHeight = size.height / 14;
    final redPaint = Paint()..color = const Color(0xFFCC0000);
    final whitePaint = Paint()..color = Colors.white;

    for (int i = 0; i < 14; i++) {
      canvas.drawRect(
        Rect.fromLTWH(0, i * stripeHeight, size.width, stripeHeight),
        i.isEven ? redPaint : whitePaint,
      );
    }

    // Canton: Top-left blue rectangle (covers 8 stripes and half width)
    final bluePaint = Paint()..color = const Color(0xFF000066);
    final cantonWidth = size.width * 0.52;
    final cantonHeight = stripeHeight * 8;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, cantonWidth, cantonHeight),
      bluePaint,
    );

    // Yellow crescent and 14-pointed star
    final yellowPaint = Paint()..color = const Color(0xFFFFCC00);

    // Crescent
    final crescentCenter = Offset(cantonWidth * 0.35, cantonHeight * 0.5);
    final crescentRadius = cantonHeight * 0.35;
    final crescentPath = Path()
      ..addOval(Rect.fromCircle(center: crescentCenter, radius: crescentRadius));

    final cutoutCenter = Offset(cantonWidth * 0.42, cantonHeight * 0.5);
    final cutoutRadius = cantonHeight * 0.30;
    final cutoutPath = Path()
      ..addOval(Rect.fromCircle(center: cutoutCenter, radius: cutoutRadius));

    final finalCrescent = Path.combine(PathOperation.difference, crescentPath, cutoutPath);
    canvas.drawPath(finalCrescent, yellowPaint);

    // 14-pointed star
    final starCenter = Offset(cantonWidth * 0.68, cantonHeight * 0.5);
    _drawStar(canvas, starCenter, 14, cantonHeight * 0.3, cantonHeight * 0.15, yellowPaint);
  }

  void _drawSingaporeFlag(Canvas canvas, Size size) {
    // Top half red, bottom half white
    final redPaint = Paint()..color = const Color(0xFFED2939);
    final whitePaint = Paint()..color = Colors.white;

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height / 2), redPaint);
    canvas.drawRect(Rect.fromLTWH(0, size.height / 2, size.width, size.height / 2), whitePaint);

    // White crescent on upper-left
    final crescentCenter = Offset(size.width * 0.28, size.height * 0.25);
    final crescentRadius = size.height * 0.18;
    final crescentPath = Path()
      ..addOval(Rect.fromCircle(center: crescentCenter, radius: crescentRadius));

    final cutoutCenter = Offset(size.width * 0.32, size.height * 0.25);
    final cutoutRadius = size.height * 0.15;
    final cutoutPath = Path()
      ..addOval(Rect.fromCircle(center: cutoutCenter, radius: cutoutRadius));

    final finalCrescent = Path.combine(PathOperation.difference, crescentPath, cutoutPath);
    canvas.drawPath(finalCrescent, whitePaint);

    // 5 stars in pentagon circle
    final groupCenter = Offset(size.width * 0.38, size.height * 0.25);
    final orbitRadius = size.height * 0.10;
    for (int i = 0; i < 5; i++) {
      final angle = -pi / 2 + i * (2 * pi / 5);
      final starPos = Offset(
        groupCenter.dx + orbitRadius * cos(angle),
        groupCenter.dy + orbitRadius * sin(angle),
      );
      _drawStar(canvas, starPos, 5, size.height * 0.04, size.height * 0.02, whitePaint);
    }
  }

  void _drawIndiaFlag(Canvas canvas, Size size) {
    // 3 horizontal bands: Saffron, White, Green
    final bandH = size.height / 3;
    final saffronPaint = Paint()..color = const Color(0xFFFF9933);
    final whitePaint = Paint()..color = Colors.white;
    final greenPaint = Paint()..color = const Color(0xFF138808);

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, bandH), saffronPaint);
    canvas.drawRect(Rect.fromLTWH(0, bandH, size.width, bandH), whitePaint);
    canvas.drawRect(Rect.fromLTWH(0, bandH * 2, size.width, bandH), greenPaint);

    // Ashoka Chakra in the center (Navy Blue)
    final navyPaint = Paint()
      ..color = const Color(0xFF000080)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final center = Offset(size.width / 2, size.height / 2);
    final chakraRadius = bandH * 0.42;

    canvas.drawCircle(center, chakraRadius, navyPaint);

    // Hub
    final hubPaint = Paint()..color = const Color(0xFF000080);
    canvas.drawCircle(center, chakraRadius * 0.18, hubPaint);

    // 24 Spokes
    for (int i = 0; i < 24; i++) {
      final angle = i * (2 * pi / 24);
      final p2 = Offset(
        center.dx + chakraRadius * cos(angle),
        center.dy + chakraRadius * sin(angle),
      );
      canvas.drawLine(center, p2, navyPaint);
    }
  }

  void _drawStar(Canvas canvas, Offset center, int points, double outerRadius, double innerRadius, Paint paint) {
    final path = Path();
    final double step = pi / points;
    double currentAngle = -pi / 2;

    for (int i = 0; i < 2 * points; i++) {
      final radius = i.isEven ? outerRadius : innerRadius;
      final x = center.dx + radius * cos(currentAngle);
      final y = center.dy + radius * sin(currentAngle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      currentAngle += step;
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

