import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

class GoalProgressCard extends StatelessWidget {
  final double startWeight;
  final double currentWeight;
  final double targetWeight;

  const GoalProgressCard({
    super.key,
    required this.startWeight,
    required this.currentWeight,
    required this.targetWeight,
  });

  @override
  Widget build(BuildContext context) {
    final totalToLose = startWeight - targetWeight;
    final lost = startWeight - currentWeight;
    final progress =
        totalToLose > 0 ? (lost / totalToLose).clamp(0.0, 1.0) : 0.0;
    final remaining = (targetWeight - currentWeight).abs();

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.08),
            AppColors.accent.withValues(alpha: 0.04),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Goal Progress',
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
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius:
                      BorderRadius.circular(AppSpacing.borderRadiusSmall),
                ),
                child: Text(
                  '${(progress * 100).round()}%',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Stats row
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  label: 'Start',
                  value: '${startWeight.toStringAsFixed(1)} kg',
                  color: AppColors.textSecondary,
                ),
              ),
              Expanded(
                child: _StatItem(
                  label: 'Current',
                  value: '${currentWeight.toStringAsFixed(1)} kg',
                  color: AppColors.primary,
                ),
              ),
              Expanded(
                child: _StatItem(
                  label: 'Target',
                  value: '${targetWeight.toStringAsFixed(1)} kg',
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          // Summary text
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.08),
              borderRadius:
                  BorderRadius.circular(AppSpacing.borderRadiusSmall),
            ),
            child: Text(
              'You\'ve lost ${lost.toStringAsFixed(1)} kg so far. '
              '${remaining.toStringAsFixed(1)} kg remaining to reach your goal.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.success,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.labelLarge.copyWith(color: color),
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
