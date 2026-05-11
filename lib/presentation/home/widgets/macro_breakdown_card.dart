import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/macro_ring.dart';

class MacroBreakdownCard extends StatelessWidget {
  final double proteinCurrent;
  final double proteinTarget;
  final double carbsCurrent;
  final double carbsTarget;
  final double fatCurrent;
  final double fatTarget;

  const MacroBreakdownCard({
    super.key,
    required this.proteinCurrent,
    required this.proteinTarget,
    required this.carbsCurrent,
    required this.carbsTarget,
    required this.fatCurrent,
    required this.fatTarget,
  });

  @override
  Widget build(BuildContext context) {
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
          Text(
            'Macros',
            style: AppTypography.h4.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              MacroRing(
                label: 'Protein',
                current: proteinCurrent,
                target: proteinTarget,
                color: AppColors.protein,
                size: 90,
              ),
              MacroRing(
                label: 'Carbs',
                current: carbsCurrent,
                target: carbsTarget,
                color: AppColors.carbs,
                size: 90,
              ),
              MacroRing(
                label: 'Fat',
                current: fatCurrent,
                target: fatTarget,
                color: AppColors.fat,
                size: 90,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
