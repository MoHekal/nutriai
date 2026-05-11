import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

class ProteinConsistencyCard extends StatelessWidget {
  final int daysOnTarget;
  final int totalDays;

  const ProteinConsistencyCard({
    super.key,
    required this.daysOnTarget,
    required this.totalDays,
  });

  @override
  Widget build(BuildContext context) {
    final rate = totalDays > 0 ? daysOnTarget / totalDays : 0.0;
    final color = rate >= 0.7 ? AppColors.success : AppColors.warning;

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
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.protein.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.egg_rounded,
                  color: AppColors.protein,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Protein Target',
                style: AppTypography.labelLarge.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Days visualization
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(totalDays, (index) {
              final isHit = index < daysOnTarget;
              return Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isHit
                      ? AppColors.protein.withValues(alpha: 0.15)
                      : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isHit
                        ? AppColors.protein.withValues(alpha: 0.3)
                        : AppColors.border.withValues(alpha: 0.3),
                  ),
                ),
                child: Center(
                  child: isHit
                      ? const Icon(
                          Icons.check_rounded,
                          color: AppColors.protein,
                          size: 18,
                        )
                      : const Icon(
                          Icons.close_rounded,
                          color: AppColors.textTertiary,
                          size: 14,
                        ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Days labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                .map((d) => SizedBox(
                      width: 36,
                      child: Center(
                        child: Text(
                          d,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: AppSpacing.md),

          // Summary
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius:
                  BorderRadius.circular(AppSpacing.borderRadiusSmall),
            ),
            child: Text(
              '$daysOnTarget/$totalDays days on target (${(rate * 100).round()}%)',
              style: AppTypography.labelMedium.copyWith(color: color),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
