import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../providers/progress_provider.dart';
import '../widgets/calorie_trend_chart.dart';
import '../widgets/goal_progress_card.dart';
import '../widgets/macro_consistency_chart.dart';
import '../widgets/weight_trend_chart.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Progress',
                style: AppTypography.h2.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Track your nutrition and fitness trends.',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Goal progress
              GoalProgressCard(
                startWeight: progress.startWeight,
                currentWeight: progress.currentWeight,
                targetWeight: progress.targetWeight,
              ),
              const SizedBox(height: AppSpacing.md),

              // Calorie trend
              CalorieTrendChart(
                weeklyData: progress.weeklyData,
                targetCalories: progress.targetCalories,
              ),
              const SizedBox(height: AppSpacing.md),

              // Macro consistency
              MacroConsistencyChart(
                weeklyData: progress.weeklyData,
              ),
              const SizedBox(height: AppSpacing.md),

              // Weight trend
              WeightTrendChart(
                weightHistory: progress.weightHistory,
                targetWeight: progress.targetWeight,
              ),
              const SizedBox(height: AppSpacing.md),

              // Weekly report button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => context.push(RouteNames.report),
                  icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                  label: const Text('View Weekly Report'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.accent,
                    side: BorderSide(
                      color: AppColors.accent.withValues(alpha: 0.3),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm + 4,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppSpacing.borderRadius),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}
