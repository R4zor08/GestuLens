import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Abstract cyan wave bands used on the splash screen.
class WaveBackground extends StatelessWidget {
  const WaveBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primaryBackground,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 220,
            child: CustomPaint(painter: _WavePainter(flip: false)),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 200,
            child: CustomPaint(painter: _WavePainter(flip: true)),
          ),
          child,
        ],
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter({required this.flip});

  final bool flip;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [
      AppColors.primaryAccent.withValues(alpha: 0.22),
      AppColors.primaryAccent.withValues(alpha: 0.12),
      AppColors.secondaryAccent.withValues(alpha: 0.08),
    ];

    for (var i = 0; i < 3; i++) {
      final path = Path();
      final amplitude = 18.0 + i * 10;
      final yBase = flip
          ? size.height * (0.35 + i * 0.18)
          : size.height * (0.35 + i * 0.16);
      path.moveTo(0, flip ? size.height : 0);
      path.lineTo(0, yBase);
      for (double x = 0; x <= size.width; x += 1) {
        final y =
            yBase +
            math.sin((x / size.width) * math.pi * 2 + i) * amplitude +
            math.cos((x / size.width) * math.pi * 3 + i * 0.6) *
                (amplitude * 0.35);
        path.lineTo(x, y);
      }
      path.lineTo(size.width, flip ? size.height : 0);
      path.close();
      canvas.drawPath(path, Paint()..color = colors[i]);
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) =>
      oldDelegate.flip != flip;
}
