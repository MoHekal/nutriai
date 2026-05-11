import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/user.dart';
import '../providers/onboarding_provider.dart';

class ProfileSetupPage extends ConsumerStatefulWidget {
  const ProfileSetupPage({super.key});

  @override
  ConsumerState<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends ConsumerState<ProfileSetupPage> {
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _heightController;
  late TextEditingController _weightController;

  @override
  void initState() {
    super.initState();
    final data = ref.read(onboardingProvider);
    _nameController = TextEditingController(text: data.name);
    _ageController = TextEditingController(
      text: data.age != null ? data.age.toString() : '',
    );
    _heightController = TextEditingController(
      text: data.heightCm != null ? data.heightCm!.round().toString() : '',
    );
    _weightController = TextEditingController(
      text: data.weightKg != null ? data.weightKg!.round().toString() : '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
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
            'Tell us about yourself',
            style: AppTypography.h2.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'We use this to calculate your daily nutrition targets.',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Name
          Text(
            'Your Name',
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              hintText: 'Enter your name',
              prefixIcon: Icon(Icons.person_outline),
            ),
            onChanged: notifier.setName,
          ),
          const SizedBox(height: AppSpacing.lg),

          // Age
          Text(
            'Age',
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _ageController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: 'e.g. 28',
              prefixIcon: Icon(Icons.cake_outlined),
            ),
            onChanged: (value) {
              final age = int.tryParse(value);
              if (age != null) notifier.setAge(age);
            },
          ),
          const SizedBox(height: AppSpacing.lg),

          // Gender
          Text(
            'Gender',
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: Gender.values.map((gender) {
              final isSelected = data.gender == gender;
              final label = switch (gender) {
                Gender.male => 'Male',
                Gender.female => 'Female',
                Gender.other => 'Other',
                Gender.preferNotToSay => 'Prefer not to say',
              };
              return ChoiceChip(
                label: Text(label),
                selected: isSelected,
                onSelected: (_) => notifier.setGender(gender),
                selectedColor: AppColors.primary.withValues(alpha: 0.15),
                labelStyle: AppTypography.labelMedium.copyWith(
                  color: isSelected ? AppColors.primary : AppColors.textPrimary,
                ),
                side: BorderSide(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppSpacing.borderRadiusSmall),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Height
          Text(
            'Height (cm)',
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _heightController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: 'e.g. 175',
              prefixIcon: Icon(Icons.height),
              suffixText: 'cm',
            ),
            onChanged: (value) {
              final height = double.tryParse(value);
              if (height != null) notifier.setHeight(height);
            },
          ),
          const SizedBox(height: AppSpacing.lg),

          // Weight
          Text(
            'Weight (kg)',
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _weightController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: 'e.g. 75',
              prefixIcon: Icon(Icons.monitor_weight_outlined),
              suffixText: 'kg',
            ),
            onChanged: (value) {
              final weight = double.tryParse(value);
              if (weight != null) notifier.setWeight(weight);
            },
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}
