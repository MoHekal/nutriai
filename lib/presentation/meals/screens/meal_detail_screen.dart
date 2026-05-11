import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/macro_ring.dart';
import '../../../domain/entities/meal.dart';
import '../../../services/storage/local_photo_storage.dart';
import '../providers/meal_log_provider.dart';
import '../widgets/meal_item_tile.dart';

class MealDetailScreen extends ConsumerWidget {
  final String mealId;

  const MealDetailScreen({super.key, required this.mealId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mealState = ref.watch(mealLogProvider);
    final meal = mealState.meals.where((m) => m.id == mealId).firstOrNull;

    if (meal == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.search_off_rounded,
                size: 64,
                color: AppColors.textTertiary,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Meal not found',
                style: AppTypography.h4.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final nutrition = meal.totalNutrition;
    final typeLabel = switch (meal.type) {
      MealType.breakfast => 'Breakfast',
      MealType.lunch => 'Lunch',
      MealType.dinner => 'Dinner',
      MealType.snack => 'Snack',
    };
    final sourceLabel = switch (meal.source) {
      MealSource.photo => 'Photo Analysis',
      MealSource.text => 'Text Input',
      MealSource.barcode => 'Barcode Scan',
      MealSource.quick => 'Quick Add',
      MealSource.manual => 'Manual Entry',
      MealSource.recipe => 'From Recipe',
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(typeLabel),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') {
                ref.read(mealLogProvider.notifier).removeMeal(mealId);
                context.pop();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 18),
                    SizedBox(width: 8),
                    Text('Edit'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 18, color: AppColors.error),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: AppColors.error)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Meal photo
            if (meal.photoUrl != null)
              Builder(builder: (context) {
                final storage = ref.read(localPhotoStorageProvider);
                final bytes = storage.getPhoto(meal.photoUrl!);
                return Container(
                  width: double.infinity,
                  height: 200,
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius:
                        BorderRadius.circular(AppSpacing.borderRadiusLarge),
                  ),
                  child: ClipRRect(
                    borderRadius:
                        BorderRadius.circular(AppSpacing.borderRadiusLarge),
                    child: bytes != null
                        ? Image.memory(
                            bytes,
                            width: double.infinity,
                            height: 200,
                            fit: BoxFit.cover,
                          )
                        : const Center(
                            child: Icon(
                              Icons.photo_rounded,
                              size: 48,
                              color: AppColors.textTertiary,
                            ),
                          ),
                  ),
                );
              }),

            // Source and time info
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius:
                        BorderRadius.circular(AppSpacing.borderRadiusSmall),
                  ),
                  child: Text(
                    sourceLabel,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                if (meal.confidenceScore != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.1),
                      borderRadius:
                          BorderRadius.circular(AppSpacing.borderRadiusSmall),
                    ),
                    child: Text(
                      '${(meal.confidenceScore! * 100).round()}% confidence',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                const Spacer(),
                Text(
                  '${meal.loggedAt.hour.toString().padLeft(2, '0')}:${meal.loggedAt.minute.toString().padLeft(2, '0')}',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Macro rings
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
                children: [
                  // Calorie header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${nutrition.calories.round()}',
                        style: AppTypography.number.copyWith(
                          color: AppColors.calories,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'kcal',
                        style: AppTypography.bodyLarge.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      MacroRing(
                        label: 'Protein',
                        current: nutrition.proteinG,
                        target: nutrition.proteinG,
                        color: AppColors.protein,
                        size: 72,
                      ),
                      MacroRing(
                        label: 'Carbs',
                        current: nutrition.carbsG,
                        target: nutrition.carbsG,
                        color: AppColors.carbs,
                        size: 72,
                      ),
                      MacroRing(
                        label: 'Fat',
                        current: nutrition.fatG,
                        target: nutrition.fatG,
                        color: AppColors.fat,
                        size: 72,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Meal items
            Text(
              'Items (${meal.items.length})',
              style: AppTypography.h4.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius:
                    BorderRadius.circular(AppSpacing.borderRadius),
                border: Border.all(
                  color: AppColors.border.withValues(alpha: 0.5),
                ),
              ),
              child: Column(
                children: meal.items
                    .map((item) => MealItemTile(item: item))
                    .toList(),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Enhance button
            OutlinedButton.icon(
              onPressed: () {
                context.push('${RouteNames.meals}/$mealId/enhance');
              },
              icon: const Icon(Icons.auto_awesome_rounded),
              label: const Text('Enhance This Meal'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.accent,
                side: const BorderSide(color: AppColors.accent),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}
