import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class AIInsightCard extends StatelessWidget {
  final String title;
  final String message;
  final String? type;
  final VoidCallback? onDismiss;
  final VoidCallback? onTap;

  const AIInsightCard({
    super.key,
    required this.title,
    required this.message,
    this.type,
    this.onDismiss,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = _colorForType(type);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: AppSpacing.cardPadding,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              color.withValues(alpha: 0.08),
              color.withValues(alpha: 0.03),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _iconForType(type),
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.labelLarge
                        .copyWith(color: color),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: AppTypography.bodySmall.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            if (onDismiss != null)
              GestureDetector(
                onTap: onDismiss,
                child: const Icon(
                  Icons.close,
                  size: 18,
                  color: AppColors.textTertiary,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _colorForType(String? type) {
    switch (type) {
      case 'warning':
        return AppColors.warning;
      case 'achievement':
      case 'streak':
        return AppColors.success;
      case 'nutrition_tip':
      case 'pattern':
        return AppColors.accent;
      default:
        return AppColors.primary;
    }
  }

  IconData _iconForType(String? type) {
    switch (type) {
      case 'warning':
        return Icons.warning_amber_rounded;
      case 'achievement':
      case 'streak':
        return Icons.emoji_events_rounded;
      case 'nutrition_tip':
        return Icons.lightbulb_outline_rounded;
      case 'pattern':
        return Icons.insights_rounded;
      case 'workout_suggestion':
        return Icons.fitness_center_rounded;
      default:
        return Icons.auto_awesome_rounded;
    }
  }
}
