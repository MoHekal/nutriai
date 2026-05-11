import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../providers/onboarding_provider.dart';

class AllergySelectionPage extends ConsumerStatefulWidget {
  const AllergySelectionPage({super.key});

  @override
  ConsumerState<AllergySelectionPage> createState() =>
      _AllergySelectionPageState();
}

class _AllergySelectionPageState extends ConsumerState<AllergySelectionPage> {
  final _otherController = TextEditingController();

  static const List<_AllergenItem> _commonAllergens = [
    _AllergenItem('Dairy', Icons.water_drop_rounded),
    _AllergenItem('Eggs', Icons.egg_rounded),
    _AllergenItem('Fish', Icons.set_meal_rounded),
    _AllergenItem('Shellfish', Icons.sailing_rounded),
    _AllergenItem('Tree Nuts', Icons.park_rounded),
    _AllergenItem('Peanuts', Icons.grain_rounded),
    _AllergenItem('Wheat/Gluten', Icons.bakery_dining_rounded),
    _AllergenItem('Soy', Icons.spa_rounded),
    _AllergenItem('Sesame', Icons.grass_rounded),
  ];

  @override
  void dispose() {
    _otherController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Any food allergies?',
            style: AppTypography.h2.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Select all that apply. We\'ll make sure to flag these in meal suggestions.',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Common allergen chips
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: _commonAllergens.map((allergen) {
              final isSelected = data.allergies.contains(allergen.name);
              return FilterChip(
                avatar: Icon(
                  allergen.icon,
                  size: 18,
                  color: isSelected ? AppColors.error : AppColors.textSecondary,
                ),
                label: Text(allergen.name),
                selected: isSelected,
                onSelected: (_) => notifier.toggleAllergy(allergen.name),
                selectedColor: AppColors.error.withValues(alpha: 0.12),
                checkmarkColor: AppColors.error,
                labelStyle: AppTypography.labelMedium.copyWith(
                  color: isSelected
                      ? AppColors.error
                      : Theme.of(context).colorScheme.onSurface,
                ),
                side: BorderSide(
                  color: isSelected ? AppColors.error : AppColors.border,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppSpacing.borderRadiusSmall),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Custom allergies that are not in the common list
          ...data.allergies
              .where((a) => !_commonAllergens.any((c) => c.name == a))
              .map((custom) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Chip(
                label: Text(custom),
                deleteIcon: const Icon(Icons.close, size: 16),
                onDeleted: () => notifier.toggleAllergy(custom),
                backgroundColor: AppColors.error.withValues(alpha: 0.12),
                labelStyle: AppTypography.labelMedium.copyWith(
                  color: AppColors.error,
                ),
                side: const BorderSide(color: AppColors.error),
              ),
            );
          }),

          // Other text field
          const SizedBox(height: AppSpacing.md),
          Text(
            'Other allergies or intolerances',
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _otherController,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Corn, Mustard',
                    prefixIcon: Icon(Icons.add_circle_outline),
                  ),
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (value) {
                    if (value.trim().isNotEmpty) {
                      notifier.addCustomAllergy(value);
                      _otherController.clear();
                    }
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              IconButton(
                onPressed: () {
                  if (_otherController.text.trim().isNotEmpty) {
                    notifier.addCustomAllergy(_otherController.text);
                    _otherController.clear();
                  }
                },
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // No allergies info
          if (data.allergies.isEmpty)
            Container(
              padding: AppSpacing.cardPadding,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.08),
                borderRadius:
                    BorderRadius.circular(AppSpacing.borderRadius),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    color: AppColors.success,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'No allergies selected. If you have none, just continue to the next step.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}

class _AllergenItem {
  final String name;
  final IconData icon;

  const _AllergenItem(this.name, this.icon);
}
