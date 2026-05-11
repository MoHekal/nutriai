import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/meal_enhancement.dart';

class MealEnhancementScreen extends ConsumerStatefulWidget {
  final String mealId;

  const MealEnhancementScreen({super.key, required this.mealId});

  @override
  ConsumerState<MealEnhancementScreen> createState() =>
      _MealEnhancementScreenState();
}

class _MealEnhancementScreenState
    extends ConsumerState<MealEnhancementScreen> {
  final Map<String, bool?> _responses = {};

  // Mock enhancements
  final List<MealEnhancement> _enhancements = [
    MealEnhancement(
      id: 'enh-1',
      userId: 'mock-user',
      mealId: 'meal-1',
      suggestionText: 'Add a handful of almonds',
      reasonText:
          'Your meal is low in healthy fats. Almonds provide heart-healthy monounsaturated fats and vitamin E.',
      expectedBenefit: '+6g healthy fat, +4g protein',
      calorieDelta: 85,
      proteinDelta: 4,
      createdAt: DateTime.now(),
    ),
    MealEnhancement(
      id: 'enh-2',
      userId: 'mock-user',
      mealId: 'meal-1',
      suggestionText: 'Swap white rice for quinoa',
      reasonText:
          'Quinoa offers a complete protein profile with all 9 essential amino acids, plus more fiber.',
      expectedBenefit: '+8g protein, +3g fiber',
      swapFrom: 'White Rice',
      swapTo: 'Quinoa',
      calorieDelta: -10,
      proteinDelta: 8,
      createdAt: DateTime.now(),
    ),
    MealEnhancement(
      id: 'enh-3',
      userId: 'mock-user',
      mealId: 'meal-1',
      suggestionText: 'Add spinach to your plate',
      reasonText:
          'Spinach is packed with iron, magnesium, and folate. It helps muscle recovery and energy levels.',
      expectedBenefit: '+3g fiber, rich in iron',
      calorieDelta: 15,
      proteinDelta: 2,
      createdAt: DateTime.now(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enhance Your Meal'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: AppSpacing.cardPadding,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.accent.withValues(alpha: 0.08),
                    AppColors.primary.withValues(alpha: 0.04),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    BorderRadius.circular(AppSpacing.borderRadiusLarge),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: AppColors.accent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI Suggestions',
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.accent,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Here are ways to improve this meal\'s nutritional balance.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Suggestion cards
            ..._enhancements.map((enhancement) {
              final response = _responses[enhancement.id];
              final isAccepted = response == true;
              final isRejected = response == false;

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: AppSpacing.cardPadding,
                  decoration: BoxDecoration(
                    color: isAccepted
                        ? AppColors.success.withValues(alpha: 0.05)
                        : isRejected
                            ? AppColors.surfaceVariant.withValues(alpha: 0.5)
                            : Theme.of(context).colorScheme.surface,
                    borderRadius:
                        BorderRadius.circular(AppSpacing.borderRadiusLarge),
                    border: Border.all(
                      color: isAccepted
                          ? AppColors.success.withValues(alpha: 0.3)
                          : isRejected
                              ? AppColors.border.withValues(alpha: 0.3)
                              : AppColors.border.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title row
                      Row(
                        children: [
                          if (enhancement.isSwapSuggestion)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.warning
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'SWAP',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.warning,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10,
                                ),
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.success
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'ADD',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          const Spacer(),
                          if (isAccepted)
                            const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.success,
                              size: 20,
                            ),
                          if (isRejected)
                            const Icon(
                              Icons.cancel_rounded,
                              color: AppColors.textTertiary,
                              size: 20,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // Suggestion text
                      Text(
                        enhancement.suggestionText,
                        style: AppTypography.labelLarge.copyWith(
                          color: isRejected
                              ? AppColors.textTertiary
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),

                      // Swap details
                      if (enhancement.isSwapSuggestion) ...[
                        Row(
                          children: [
                            Text(
                              enhancement.swapFrom!,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.error,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm),
                              child: Icon(
                                Icons.arrow_forward,
                                size: 14,
                                color: AppColors.textTertiary,
                              ),
                            ),
                            Text(
                              enhancement.swapTo!,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                      ],

                      // Reason
                      Text(
                        enhancement.reasonText,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // Expected benefit
                      if (enhancement.expectedBenefit != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            enhancement.expectedBenefit!,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                      // Action buttons
                      if (response == null) ...[
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  setState(() {
                                    _responses[enhancement.id] = false;
                                  });
                                },
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 40),
                                  foregroundColor: AppColors.textSecondary,
                                  side: const BorderSide(
                                      color: AppColors.border),
                                ),
                                child: const Text('Skip'),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    _responses[enhancement.id] = true;
                                  });
                                },
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(0, 40),
                                  backgroundColor: AppColors.success,
                                ),
                                child: const Text('Accept'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}
