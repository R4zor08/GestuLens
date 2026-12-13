import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class ToolboxAction {
  const ToolboxAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool enabled;
}

class ToolboxGrid extends StatelessWidget {
  const ToolboxGrid({
    super.key,
    required this.actions,
    this.crossAxisCount = 4,
  });

  final List<ToolboxAction> actions;
  final int crossAxisCount;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.95,
      ),
      itemBuilder: (context, index) {
        final action = actions[index];
        final enabled = action.enabled && action.onTap != null;
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? action.onTap : null,
            borderRadius: BorderRadius.circular(16),
            child: Ink(
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: enabled
                      ? AppColors.border
                      : AppColors.border.withValues(alpha: 0.4),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    action.icon,
                    color: enabled
                        ? AppColors.primaryAccent
                        : AppColors.secondaryText,
                    size: 26,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    action.label,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: enabled
                          ? AppColors.mainText
                          : AppColors.secondaryText,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
