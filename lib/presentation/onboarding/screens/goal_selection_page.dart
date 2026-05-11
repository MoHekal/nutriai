import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/user.dart';
import '../providers/onboarding_provider.dart';

class GoalSelectionPage extends ConsumerWidget {
  const GoalSelectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);

    final goals = [
      const _GoalOption(
        type: GoalType.loseWeight,
        icon: Icons.trending_down_rounded,
        title: 'Lose Weight',
        description: 'Reduce body fat while preserving muscle mass',
        color: AppColors.error,
      ),
      const _GoalOption(
        type: GoalType.gainMuscle,
        icon: Icons.fitness_center_rounded,
        title: 'Gain Muscle',
        description: 'Build lean muscle with proper nutrition support',
        color: AppColors.primary,
      ),
      const _GoalOption(
        type: GoalType.maintain,
        icon: Icons.balance_rounded,
        title: 'Maintain Weight',
        description: 'Keep your current weight with balanced nutrition',
        color: AppColors.success,
      ),
      const _GoalOption(
        type: GoalType.recomp,
        icon: Icons.swap_vert_rounded,
        title: 'Body Recomposition',
        description: 'Lose fat and gain muscle simultaneously',
        color: AppColors.accent,
      ),
      const _GoalOption(
        type: GoalType.generalHealth,
        icon: Icons.favorite_rounded,
        title: 'General Health',
        description: 'Improve overall health with balanced eating habits',
        color: AppColors.warning,
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.lg),
          Text(
            'What is your goal?',
            style: AppTypography.h2.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'This helps us tailor your daily nutrition targets.',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ...goals.map((goal) {
            final isSelected = data.goalType == goal.type;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: GestureDetector(
                onTap: () => notifier.setGoalType(goal.type),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: AppSpacing.cardPadding,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? goal.color.withValues(alpha: 0.08)
                        : Theme.of(context).colorScheme.surface,
                    borderRadius:
                        BorderRadius.circular(AppSpacing.borderRadiusLarge),
                    border: Border.all(
                      color: isSelected
                          ? goal.color
                          : AppColors.border,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: goal.color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          goal.icon,
                          color: goal.color,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              goal.title,
                              style: AppTypography.labelLarge.copyWith(
                                color: isSelected
                                    ? goal.color
                                    : Theme.of(context)
                                        .colorScheme
                                        .onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              goal.description,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        Icon(
                          Icons.check_circle_rounded,
                          color: goal.color,
                          size: 24,
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

class _GoalOption {
  final GoalType type;
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  const _GoalOption({
    required this.type,
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });
}
