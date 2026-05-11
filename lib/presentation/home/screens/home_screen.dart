import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../providers/daily_summary_provider.dart';
import '../widgets/ai_insight_banner.dart';
import '../widgets/calorie_summary_card.dart';
import '../widgets/health_activity_card.dart';
import '../widgets/macro_breakdown_card.dart';
import '../widgets/streak_indicator.dart';
import '../widgets/water_tracker_card.dart';
import '../widgets/workout_summary_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(dailySummaryProvider);
    final targetCalories = ref.watch(dailyTargetCaloriesProvider);
    final targetProtein = ref.watch(dailyTargetProteinProvider);
    final targetCarbs = ref.watch(dailyTargetCarbsProvider);
    final targetFat = ref.watch(dailyTargetFatProvider);
    final streak = ref.watch(currentStreakProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.sm),
              // Greeting and streak
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greeting(),
                          style: AppTypography.h2.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Here\'s your nutrition snapshot for today.',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton(
                    icon: const Icon(Icons.settings,
                        color: AppColors.textSecondary),
                    onPressed: () => context.push(RouteNames.settings),
                  ),
                  StreakIndicator(streakDays: streak),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Calorie summary
              CalorieSummaryCard(
                consumed: summary.totalNutrition.calories,
                target: targetCalories.toDouble(),
                burned: summary.totalCaloriesBurned.toDouble(),
              ),
              const SizedBox(height: AppSpacing.md),

              // Macro breakdown
              MacroBreakdownCard(
                proteinCurrent: summary.totalNutrition.proteinG,
                proteinTarget: targetProtein.toDouble(),
                carbsCurrent: summary.totalNutrition.carbsG,
                carbsTarget: targetCarbs.toDouble(),
                fatCurrent: summary.totalNutrition.fatG,
                fatTarget: targetFat.toDouble(),
              ),
              const SizedBox(height: AppSpacing.md),

              // Water intake tracker
              const WaterTrackerCard(),
              const SizedBox(height: AppSpacing.md),

              // Workout summary
              WorkoutSummaryCard(
                workoutCount: 1,
                totalMinutes: summary.totalWorkoutMinutes,
                caloriesBurned: summary.totalCaloriesBurned,
              ),
              const SizedBox(height: AppSpacing.md),

              // Health & Activity
              const HealthActivityCard(),
              const SizedBox(height: AppSpacing.md),

              // AI Insight
              AIInsightBanner(
                title: 'Protein Insight',
                message:
                    'You\'re at 80% of your protein target. Adding a Greek yogurt '
                    'with your afternoon snack would help you hit your goal.',
                type: 'nutrition_tip',
                onDismiss: () {},
                onTap: () {},
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}
