import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/calorie_bar.dart';
import '../../../domain/entities/meal.dart';
import '../../../services/storage/local_photo_storage.dart';
import '../../home/providers/daily_summary_provider.dart';
import '../providers/meal_log_provider.dart';
import '../widgets/meal_item_tile.dart';

class MealLogScreen extends ConsumerWidget {
  const MealLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mealState = ref.watch(mealLogProvider);
    final targetCalories = ref.watch(dailyTargetCaloriesProvider);

    final totalCalories = mealState.meals.fold<double>(
      0,
      (sum, m) => sum + m.totalNutrition.calories,
    );

    final groupedMeals = <MealType, List<Meal>>{};
    for (final type in MealType.values) {
      final mealsOfType =
          mealState.meals.where((m) => m.type == type).toList();
      if (mealsOfType.isNotEmpty) {
        groupedMeals[type] = mealsOfType;
      }
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: AppSpacing.screenPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Meal Log',
                      style: AppTypography.h2.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Today\'s meals',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Calorie progress
                    Container(
                      padding: AppSpacing.cardPadding,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(
                            AppSpacing.borderRadiusLarge),
                        border: Border.all(
                          color: AppColors.border.withValues(alpha: 0.5),
                        ),
                      ),
                      child: CalorieBar(
                        consumed: totalCalories,
                        target: targetCalories.toDouble(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ),

              // Grouped meals
              if (groupedMeals.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.restaurant_menu_rounded,
                          size: 64,
                          color: AppColors.textTertiary.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'No meals logged yet',
                          style: AppTypography.h4.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Tap + to log your first meal',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...groupedMeals.entries.map((entry) {
                  final typeLabel = switch (entry.key) {
                    MealType.breakfast => 'Breakfast',
                    MealType.lunch => 'Lunch',
                    MealType.dinner => 'Dinner',
                    MealType.snack => 'Snack',
                  };
                  final typeIcon = switch (entry.key) {
                    MealType.breakfast => Icons.wb_sunny_rounded,
                    MealType.lunch => Icons.wb_cloudy_rounded,
                    MealType.dinner => Icons.nightlight_round,
                    MealType.snack => Icons.cookie_rounded,
                  };
                  final sectionCalories = entry.value.fold<double>(
                    0,
                    (sum, m) => sum + m.totalNutrition.calories,
                  );

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                          ),
                          child: Row(
                            children: [
                              Icon(typeIcon,
                                  size: 18, color: AppColors.textSecondary),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                typeLabel,
                                style: AppTypography.labelLarge.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${sectionCalories.round()} kcal',
                                style: AppTypography.labelMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        ...entry.value.map((meal) {
                          return Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(
                                  AppSpacing.borderRadius),
                              border: Border.all(
                                color:
                                    AppColors.border.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (meal.photoUrl != null)
                                  Padding(
                                    padding: const EdgeInsets.all(
                                        AppSpacing.sm),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                          AppSpacing.borderRadiusSmall),
                                      child: _buildMealThumbnail(
                                        ref, meal.photoUrl!,
                                      ),
                                    ),
                                  ),
                                Expanded(
                                  child: Column(
                                    children: meal.items
                                        .map((item) => MealItemTile(
                                              item: item,
                                              onTap: () => context.push(
                                                '${RouteNames.meals}/${meal.id}',
                                              ),
                                            ))
                                        .toList(),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  );
                }),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddOptions(context),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showAddOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.borderRadiusLarge),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Log a Meal',
                  style: AppTypography.h3.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _AddOption(
                  icon: Icons.camera_alt_rounded,
                  label: 'Take a Photo',
                  subtitle: 'AI analyzes your meal from a photo',
                  color: AppColors.primary,
                  onTap: () {
                    Navigator.pop(context);
                    context.push(RouteNames.mealPhoto);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                _AddOption(
                  icon: Icons.edit_rounded,
                  label: 'Describe Your Meal',
                  subtitle: 'Type what you ate for AI analysis',
                  color: AppColors.accent,
                  onTap: () {
                    Navigator.pop(context);
                    context.push(RouteNames.mealText);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                _AddOption(
                  icon: Icons.bolt_rounded,
                  label: 'Quick Add',
                  subtitle: 'Enter calories manually',
                  color: AppColors.warning,
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMealThumbnail(WidgetRef ref, String photoKey) {
    final storage = ref.read(localPhotoStorageProvider);
    final bytes = storage.getPhoto(photoKey);
    if (bytes != null) {
      return Image.memory(
        bytes,
        width: 48,
        height: 48,
        fit: BoxFit.cover,
      );
    }
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusSmall),
      ),
      child: const Icon(
        Icons.photo_rounded,
        size: 24,
        color: AppColors.textTertiary,
      ),
    );
  }
}

class _AddOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _AddOption({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
      ),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        label,
        style: AppTypography.labelLarge.copyWith(
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTypography.caption.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: AppColors.textTertiary,
      ),
    );
  }
}
