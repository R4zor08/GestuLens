import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';

class ModelStatusBanner extends StatelessWidget {
  const ModelStatusBanner({
    super.key,
    required this.isAvailable,
    this.message,
    this.compact = false,
  });

  final bool isAvailable;
  final String? message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = isAvailable ? AppColors.success : AppColors.warning;
    final text = isAvailable
        ? 'CNN model loaded — recognition enabled'
        : (message ?? AppConstants.modelUnavailableMessage);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 14,
        vertical: compact ? 10 : 12,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBackground.withValues(alpha: compact ? 0.92 : 1),
        gradient: isAvailable
            ? null
            : LinearGradient(
                colors: [
                  color.withValues(alpha: 0.16),
                  color.withValues(alpha: 0.08),
                ],
              ),
        borderRadius: BorderRadius.circular(compact ? 16 : 14),
        border: Border.all(color: color.withValues(alpha: 0.45)),
        boxShadow: compact
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isAvailable
                ? Icons.check_circle_outline
                : Icons.model_training_outlined,
            color: color,
            size: compact ? 18 : 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (compact && !isAvailable)
                  Text(
                    'AI Model Not Available',
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: color, fontWeight: FontWeight.w700),
                  ),
                if (compact && !isAvailable) const SizedBox(height: 4),
                Text(
                  compact && !isAvailable
                      ? 'Train and integrate your CNN model to enable recognition.'
                      : text,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color,
                    height: 1.35,
                    fontWeight: isAvailable ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
