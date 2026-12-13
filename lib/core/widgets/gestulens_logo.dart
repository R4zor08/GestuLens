import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Showcase mark: hand silhouette inside cyan viewfinder brackets.
class GestuLensLogo extends StatelessWidget {
  const GestuLensLogo({super.key, this.size = 120, this.showGlow = true});

  final double size;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GestuLensLogoPainter(showGlow: showGlow)),
    );
  }
}

class _GestuLensLogoPainter extends CustomPainter {
  _GestuLensLogoPainter({required this.showGlow});

  final bool showGlow;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = AppColors.primaryAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.045
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fill = Paint()
      ..color = AppColors.mainText.withValues(alpha: 0.92)
      ..style = PaintingStyle.fill;

    final inset = size.width * 0.08;
    final bracket = size.width * 0.22;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );

    if (showGlow) {
      final glow = Paint()
        ..color = AppColors.primaryAccent.withValues(alpha: 0.18)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * 0.08);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect.inflate(4),
          Radius.circular(size.width * 0.12),
        ),
        glow,
      );
    }

    // Corner brackets
    void drawCorner(Offset origin, double dx, double dy) {
      canvas.drawLine(
        origin,
        Offset(origin.dx + dx * bracket, origin.dy),
        stroke,
      );
      canvas.drawLine(
        origin,
        Offset(origin.dx, origin.dy + dy * bracket),
        stroke,
      );
    }

    drawCorner(rect.topLeft, 1, 1);
    drawCorner(rect.topRight, -1, 1);
    drawCorner(rect.bottomLeft, 1, -1);
    drawCorner(rect.bottomRight, -1, -1);

    // Stylized open-hand silhouette
    final cx = size.width * 0.5;
    final cy = size.height * 0.58;
    final palmW = size.width * 0.28;
    final palmH = size.height * 0.22;
    final palm = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy), width: palmW, height: palmH),
      Radius.circular(size.width * 0.06),
    );
    canvas.drawRRect(palm, fill);

    final fingerPaint = Paint()
      ..color = AppColors.mainText.withValues(alpha: 0.92)
      ..style = PaintingStyle.fill;

    final fingers = [
      (
        cx - palmW * 0.32,
        size.height * 0.28,
        size.width * 0.07,
        size.height * 0.28,
      ),
      (
        cx - palmW * 0.08,
        size.height * 0.24,
        size.width * 0.07,
        size.height * 0.32,
      ),
      (
        cx + palmW * 0.16,
        size.height * 0.26,
        size.width * 0.07,
        size.height * 0.30,
      ),
      (
        cx + palmW * 0.38,
        size.height * 0.30,
        size.width * 0.065,
        size.height * 0.26,
      ),
    ];
    for (final f in fingers) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(f.$1, f.$2, f.$3, f.$4),
          Radius.circular(size.width * 0.035),
        ),
        fingerPaint,
      );
    }

    // Thumb
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          cx - palmW * 0.62,
          cy - palmH * 0.15,
          size.width * 0.11,
          size.height * 0.16,
        ),
        Radius.circular(size.width * 0.04),
      ),
      fingerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GestuLensLogoPainter oldDelegate) =>
      oldDelegate.showGlow != showGlow;
}
