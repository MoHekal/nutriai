import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/calorie_bar.dart';

class CalorieSummaryCard extends StatelessWidget {
  final double consumed;
  final double target;
  final double burned;

  const CalorieSummaryCard({
    super.key,
    required this.consumed,
    required this.target,
    required this.burned,
  });

  @override
  Widget build(BuildContext context) {
    final remaining = (target + burned - consumed).clamp(0, double.infinity);

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Calories',
                style: AppTypography.h4.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.calories.withValues(alpha: 0.1),
                  borderRadius:
                      BorderRadius.circular(AppSpacing.borderRadiusSmall),
                ),
                child: Text(
                  'Target: ${target.round()} kcal',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.calories,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _StatColumn(
                  label: 'Consumed',
                  value: '${consumed.round()}',
                  unit: 'kcal',
                  color: AppColors.primary,
                ),
              ),
              Container(
                width: 1,
                height: 36,
                color: AppColors.border,
              ),
              Expanded(
                child: _StatColumn(
                  label: 'Burned',
                  value: '+${burned.round()}',
                  unit: 'kcal',
                  color: AppColors.success,
                ),
              ),
              Container(
                width: 1,
                height: 36,
                color: AppColors.border,
              ),
              Expanded(
                child: _StatColumn(
                  label: 'Remaining',
                  value: '${remaining.round()}',
                  unit: 'kcal',
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          CalorieBar(
            consumed: consumed,
            target: target,
            burned: burned,
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _StatColumn({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.numberSmall.copyWith(color: color),
        ),
        Text(
          unit,
          style: AppTypography.caption.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
