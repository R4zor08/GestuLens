import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 48,
    this.iconSize,
    this.animated = false,
  });

  final double size;
  final double? iconSize;
  final bool animated;

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.brandGradient,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryAccent.withValues(alpha: 0.35),
            blurRadius: size * 0.35,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Icon(
        Icons.sign_language_rounded,
        color: AppColors.primaryBackground,
        size: iconSize ?? size * 0.5,
      ),
    );

    if (!animated) return mark;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.92, end: 1),
      duration: const Duration(milliseconds: 1400),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: mark,
    );
  }
}
