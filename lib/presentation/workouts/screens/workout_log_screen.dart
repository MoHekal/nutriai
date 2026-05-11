import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/workout.dart';
import '../providers/workout_log_provider.dart';

class WorkoutLogScreen extends ConsumerWidget {
  const WorkoutLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workoutState = ref.watch(workoutLogProvider);
    final now = DateTime.now();

    final todayWorkouts = workoutState.workouts
        .where((w) =>
            w.startedAt.year == now.year &&
            w.startedAt.month == now.month &&
            w.startedAt.day == now.day)
        .toList();

    final recentWorkouts = workoutState.workouts
        .where((w) =>
            !(w.startedAt.year == now.year &&
                w.startedAt.month == now.month &&
                w.startedAt.day == now.day))
        .toList();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.sm),
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Workouts',
                    style: AppTypography.h2.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        context.push(RouteNames.workoutTemplates),
                    icon: const Icon(Icons.grid_view_rounded, size: 18),
                    label: const Text('Templates'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Today's workouts
              Text(
                'Today',
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (todayWorkouts.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius:
                        BorderRadius.circular(AppSpacing.borderRadiusLarge),
                    border: Border.all(
                      color: AppColors.border.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.fitness_center_rounded,
                        size: 40,
                        color: AppColors.textTertiary.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'No workouts yet today',
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...todayWorkouts.map(
                    (w) => _WorkoutCard(workout: w)),
              const SizedBox(height: AppSpacing.lg),

              // Recent workouts
              if (recentWorkouts.isNotEmpty) ...[
                Text(
                  'Recent',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                ...recentWorkouts.map(
                    (w) => _WorkoutCard(workout: w)),
              ],
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RouteNames.workoutTemplates),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add Workout',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  final Workout workout;

  const _WorkoutCard({required this.workout});

  IconData _iconForType(WorkoutType type) {
    return switch (type) {
      WorkoutType.strength => Icons.fitness_center_rounded,
      WorkoutType.cardio => Icons.directions_run_rounded,
      WorkoutType.hiit => Icons.timer_rounded,
      WorkoutType.yoga => Icons.self_improvement_rounded,
      WorkoutType.flexibility => Icons.accessibility_new_rounded,
      WorkoutType.sports => Icons.sports_rounded,
      WorkoutType.walking => Icons.directions_walk_rounded,
      WorkoutType.running => Icons.directions_run_rounded,
      WorkoutType.cycling => Icons.directions_bike_rounded,
      WorkoutType.swimming => Icons.pool_rounded,
      WorkoutType.other => Icons.sports_score_rounded,
    };
  }

  Color _colorForType(WorkoutType type) {
    return switch (type) {
      WorkoutType.strength => AppColors.primary,
      WorkoutType.cardio || WorkoutType.running => AppColors.error,
      WorkoutType.hiit => AppColors.warning,
      WorkoutType.yoga || WorkoutType.flexibility => AppColors.success,
      WorkoutType.cycling => AppColors.accent,
      WorkoutType.swimming => AppColors.info,
      _ => AppColors.primary,
    };
  }

  String _typeLabel(WorkoutType type) {
    return switch (type) {
      WorkoutType.strength => 'Strength',
      WorkoutType.cardio => 'Cardio',
      WorkoutType.hiit => 'HIIT',
      WorkoutType.yoga => 'Yoga',
      WorkoutType.flexibility => 'Flexibility',
      WorkoutType.sports => 'Sports',
      WorkoutType.walking => 'Walking',
      WorkoutType.running => 'Running',
      WorkoutType.cycling => 'Cycling',
      WorkoutType.swimming => 'Swimming',
      WorkoutType.other => 'Other',
    };
  }

  String _intensityLabel(WorkoutIntensity intensity) {
    return switch (intensity) {
      WorkoutIntensity.low => 'Low',
      WorkoutIntensity.moderate => 'Moderate',
      WorkoutIntensity.high => 'High',
      WorkoutIntensity.extreme => 'Extreme',
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorForType(workout.type);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          // Type icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              _iconForType(workout.type),
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.md),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _typeLabel(workout.type),
                  style: AppTypography.labelLarge.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    if (workout.muscleGroups.isNotEmpty) ...[
                      Text(
                        workout.muscleGroups.take(2).join(', '),
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _intensityLabel(workout.intensity),
                        style: AppTypography.caption.copyWith(
                          color: color,
                          fontWeight: FontWeight.w600,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Duration and calories
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${workout.durationMinutes} min',
                style: AppTypography.labelLarge.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              if (workout.caloriesBurned != null)
                Text(
                  '${workout.caloriesBurned} kcal',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
