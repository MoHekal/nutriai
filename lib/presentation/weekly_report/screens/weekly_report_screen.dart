import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../providers/weekly_report_provider.dart';
import '../widgets/adherence_score_card.dart';
import '../widgets/focus_suggestions_card.dart';
import '../widgets/habits_summary_card.dart';
import '../widgets/protein_consistency_card.dart';

class WeeklyReportScreen extends ConsumerWidget {
  const WeeklyReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(weeklyReportProvider);

    final avgCalories =
        (report.reportJson['avg_calories'] as num?)?.toInt() ?? 0;
    final avgProtein =
        (report.reportJson['avg_protein'] as num?)?.toInt() ?? 0;
    final totalWorkouts =
        (report.reportJson['total_workouts'] as num?)?.toInt() ?? 0;
    final totalWorkoutMinutes =
        (report.reportJson['total_workout_minutes'] as num?)?.toInt() ?? 0;
    final totalCaloriesBurned =
        (report.reportJson['total_calories_burned'] as num?)?.toInt() ?? 0;
    final proteinHitDays =
        (report.reportJson['protein_hit_days'] as num?)?.toInt() ?? 0;
    final focusSuggestions =
        (report.reportJson['focus_suggestions'] as List<dynamic>?)
                ?.cast<String>() ??
            [];

    final weekStartStr =
        '${report.weekStart.day}/${report.weekStart.month}';
    final weekEndStr =
        '${report.weekEnd.day}/${report.weekEnd.month}';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Weekly Report',
                        style: AppTypography.h2.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        '$weekStartStr - $weekEndStr',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: AppColors.accent,
                      size: 24,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Adherence score
              AdherenceScoreCard(
                score: report.adherenceScore ?? 0,
              ),
              const SizedBox(height: AppSpacing.md),

              // Key stats grid
              _KeyStatsGrid(
                avgCalories: avgCalories,
                avgProtein: avgProtein,
                totalWorkouts: totalWorkouts,
                totalWorkoutMinutes: totalWorkoutMinutes,
                totalCaloriesBurned: totalCaloriesBurned,
              ),
              const SizedBox(height: AppSpacing.md),

              // Protein consistency
              ProteinConsistencyCard(
                daysOnTarget: proteinHitDays,
                totalDays: 7,
              ),
              const SizedBox(height: AppSpacing.md),

              // Highlights and improvements
              HabitsSummaryCard(
                highlights: report.highlights,
                improvements: report.improvements,
              ),
              const SizedBox(height: AppSpacing.md),

              // AI Coach narrative
              if (report.hasTextSummary) ...[
                Container(
                  padding: AppSpacing.cardPadding,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius:
                        BorderRadius.circular(AppSpacing.borderRadiusLarge),
                    border: Border.all(
                      color: AppColors.border.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.smart_toy_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'AI Coach Summary',
                            style: AppTypography.h4.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        report.reportText!,
                        style: AppTypography.bodyMedium.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.85),
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              // Focus suggestions for next week
              FocusSuggestionsCard(suggestions: focusSuggestions),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

class _KeyStatsGrid extends StatelessWidget {
  final int avgCalories;
  final int avgProtein;
  final int totalWorkouts;
  final int totalWorkoutMinutes;
  final int totalCaloriesBurned;

  const _KeyStatsGrid({
    required this.avgCalories,
    required this.avgProtein,
    required this.totalWorkouts,
    required this.totalWorkoutMinutes,
    required this.totalCaloriesBurned,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: Icons.local_fire_department_rounded,
                label: 'Avg Calories',
                value: '$avgCalories',
                unit: 'kcal/day',
                color: AppColors.calories,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _StatTile(
                icon: Icons.egg_rounded,
                label: 'Avg Protein',
                value: '$avgProtein',
                unit: 'g/day',
                color: AppColors.protein,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: Icons.fitness_center_rounded,
                label: 'Workouts',
                value: '$totalWorkouts',
                unit: 'sessions',
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _StatTile(
                icon: Icons.timer_rounded,
                label: 'Active Time',
                value: '$totalWorkoutMinutes',
                unit: 'minutes',
                color: AppColors.accent,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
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
          Icon(icon, color: color, size: 20),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: AppTypography.numberSmall.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          Text(
            unit,
            style: AppTypography.caption.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
