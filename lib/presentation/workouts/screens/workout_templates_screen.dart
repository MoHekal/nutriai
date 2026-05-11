import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/workout.dart';
import '../providers/workout_log_provider.dart';

class WorkoutTemplatesScreen extends ConsumerWidget {
  const WorkoutTemplatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templates = [
      const _WorkoutTemplate(
        name: 'Push Day',
        icon: Icons.fitness_center_rounded,
        type: WorkoutType.strength,
        muscleGroups: ['Chest', 'Shoulders', 'Triceps'],
        estimatedMinutes: 50,
        estimatedCalories: 300,
        color: AppColors.primary,
        exercises: [
          'Bench Press 4x8',
          'Overhead Press 3x10',
          'Incline Dumbbell Press 3x12',
          'Lateral Raises 3x15',
          'Tricep Dips 3x12',
        ],
      ),
      const _WorkoutTemplate(
        name: 'Pull Day',
        icon: Icons.fitness_center_rounded,
        type: WorkoutType.strength,
        muscleGroups: ['Back', 'Biceps', 'Rear Delts'],
        estimatedMinutes: 50,
        estimatedCalories: 280,
        color: AppColors.accent,
        exercises: [
          'Deadlifts 4x6',
          'Pull-ups 4x8',
          'Barbell Rows 3x10',
          'Face Pulls 3x15',
          'Barbell Curls 3x12',
        ],
      ),
      const _WorkoutTemplate(
        name: 'Leg Day',
        icon: Icons.directions_run_rounded,
        type: WorkoutType.strength,
        muscleGroups: ['Quads', 'Hamstrings', 'Glutes'],
        estimatedMinutes: 55,
        estimatedCalories: 350,
        color: AppColors.error,
        exercises: [
          'Squats 4x8',
          'Romanian Deadlifts 3x10',
          'Leg Press 3x12',
          'Walking Lunges 3x12',
          'Calf Raises 4x15',
        ],
      ),
      const _WorkoutTemplate(
        name: 'Cardio Session',
        icon: Icons.directions_run_rounded,
        type: WorkoutType.cardio,
        muscleGroups: ['Cardio', 'Endurance'],
        estimatedMinutes: 35,
        estimatedCalories: 400,
        color: AppColors.warning,
        exercises: [
          '5 min warm-up walk',
          '25 min steady-state run',
          '5 min cool-down walk',
        ],
      ),
      const _WorkoutTemplate(
        name: 'Full Body',
        icon: Icons.accessibility_new_rounded,
        type: WorkoutType.strength,
        muscleGroups: ['Full Body'],
        estimatedMinutes: 60,
        estimatedCalories: 380,
        color: AppColors.success,
        exercises: [
          'Squats 3x8',
          'Bench Press 3x8',
          'Barbell Rows 3x10',
          'Overhead Press 3x10',
          'Romanian Deadlifts 3x10',
          'Plank 3x45s',
        ],
      ),
      const _WorkoutTemplate(
        name: 'HIIT Circuit',
        icon: Icons.timer_rounded,
        type: WorkoutType.hiit,
        muscleGroups: ['Full Body', 'Cardio'],
        estimatedMinutes: 25,
        estimatedCalories: 320,
        color: AppColors.info,
        exercises: [
          'Burpees 45s/15s rest',
          'Mountain Climbers 45s/15s rest',
          'Jump Squats 45s/15s rest',
          'Push-ups 45s/15s rest',
          'High Knees 45s/15s rest',
          '4 rounds',
        ],
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Templates'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: templates.length,
        itemBuilder: (context, index) {
          final template = templates[index];
          return _TemplateCard(
            template: template,
            onQuickLog: () {
              final workout = Workout(
                id: 'wo-new-${DateTime.now().millisecondsSinceEpoch}',
                userId: 'mock-user',
                type: template.type,
                startedAt: DateTime.now(),
                durationMinutes: template.estimatedMinutes,
                intensity: WorkoutIntensity.moderate,
                caloriesBurned: template.estimatedCalories,
                muscleGroups: template.muscleGroups,
                notes: '${template.name} from template',
              );
              ref.read(workoutLogProvider.notifier).addWorkout(workout);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${template.name} logged successfully!'),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              );

              context.pop();
            },
          );
        },
      ),
    );
  }
}

class _TemplateCard extends StatefulWidget {
  final _WorkoutTemplate template;
  final VoidCallback onQuickLog;

  const _TemplateCard({
    required this.template,
    required this.onQuickLog,
  });

  @override
  State<_TemplateCard> createState() => _TemplateCardState();
}

class _TemplateCardState extends State<_TemplateCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final template = widget.template;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: [
          // Header
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: template.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      template.icon,
                      color: template.color,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          template.name,
                          style: AppTypography.labelLarge.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          template.muscleGroups.join(' / '),
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.timer_outlined,
                                size: 12, color: AppColors.textTertiary),
                            const SizedBox(width: 3),
                            Text(
                              '~${template.estimatedMinutes} min',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            const Icon(Icons.local_fire_department_outlined,
                                size: 12, color: AppColors.textTertiary),
                            const SizedBox(width: 3),
                            Text(
                              '~${template.estimatedCalories} kcal',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: AppColors.textTertiary,
                  ),
                ],
              ),
            ),
          ),

          // Expanded exercises
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(),
                  const SizedBox(height: AppSpacing.sm),
                  ...template.exercises.map((exercise) {
                    return Padding(
                      padding:
                          const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: template.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            exercise,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: widget.onQuickLog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: template.color,
                        minimumSize: const Size(double.infinity, 44),
                      ),
                      child: const Text('Quick Log This Workout'),
                    ),
                  ),
                ],
              ),
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 250),
          ),
        ],
      ),
    );
  }
}

class _WorkoutTemplate {
  final String name;
  final IconData icon;
  final WorkoutType type;
  final List<String> muscleGroups;
  final int estimatedMinutes;
  final int estimatedCalories;
  final Color color;
  final List<String> exercises;

  const _WorkoutTemplate({
    required this.name,
    required this.icon,
    required this.type,
    required this.muscleGroups,
    required this.estimatedMinutes,
    required this.estimatedCalories,
    required this.color,
    required this.exercises,
  });
}
