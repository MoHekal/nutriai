import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class CalorieBar extends StatelessWidget {
  final double consumed;
  final double target;
  final double? burned;

  const CalorieBar({
    super.key,
    required this.consumed,
    required this.target,
    this.burned,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveTarget = target + (burned ?? 0);
    final progress =
        effectiveTarget > 0 ? (consumed / effectiveTarget).clamp(0.0, 1.0) : 0.0;
    final remaining = (effectiveTarget - consumed).clamp(0, double.infinity);
    final isOver = consumed > effectiveTarget;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${consumed.round()} kcal consumed',
              style: AppTypography.labelMedium,
            ),
            Text(
              isOver
                  ? '${(consumed - effectiveTarget).round()} kcal over'
                  : '${remaining.round()} kcal remaining',
              style: AppTypography.labelMedium.copyWith(
                color: isOver ? AppColors.error : AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 12,
            backgroundColor: AppColors.primary.withValues(alpha: 0.12),
            valueColor: AlwaysStoppedAnimation<Color>(
              isOver ? AppColors.error : AppColors.primary,
            ),
          ),
        ),
        if (burned != null && burned! > 0) ...[
          const SizedBox(height: 4),
          Text(
            '+${burned!.round()} kcal from exercise',
            style: AppTypography.caption.copyWith(
              color: AppColors.success,
            ),
          ),
        ],
      ],
    );
  }
}
