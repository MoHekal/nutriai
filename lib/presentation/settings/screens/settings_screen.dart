import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../services/health/health_service.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentThemeMode = ref.watch(themeModeProvider);
    final healthAsync = ref.watch(healthDataProvider);
    final isHealthConnected = healthAsync.whenOrNull(
          data: (data) => data.isConnected,
        ) ??
        false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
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
            // Theme section
            Text(
              'Appearance',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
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
                  _ThemeOptionTile(
                    title: 'System',
                    subtitle: 'Follow device theme',
                    value: ThemeMode.system,
                    groupValue: currentThemeMode,
                    onChanged: (value) {
                      ref.read(themeModeProvider.notifier).state = value;
                    },
                  ),
                  Divider(
                    height: 1,
                    color: AppColors.border.withValues(alpha: 0.5),
                  ),
                  _ThemeOptionTile(
                    title: 'Light',
                    subtitle: 'Always use light theme',
                    value: ThemeMode.light,
                    groupValue: currentThemeMode,
                    onChanged: (value) {
                      ref.read(themeModeProvider.notifier).state = value;
                    },
                  ),
                  Divider(
                    height: 1,
                    color: AppColors.border.withValues(alpha: 0.5),
                  ),
                  _ThemeOptionTile(
                    title: 'Dark',
                    subtitle: 'Always use dark theme',
                    value: ThemeMode.dark,
                    groupValue: currentThemeMode,
                    onChanged: (value) {
                      ref.read(themeModeProvider.notifier).state = value;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Health section
            Text(
              'Health Integration',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius:
                    BorderRadius.circular(AppSpacing.borderRadiusLarge),
                border: Border.all(
                  color: AppColors.border.withValues(alpha: 0.5),
                ),
              ),
              child: ListTile(
                leading: Icon(
                  Icons.favorite_rounded,
                  color: isHealthConnected
                      ? AppColors.success
                      : AppColors.textSecondary,
                ),
                title: Text(
                  'Connect Health',
                  style: AppTypography.bodyLarge.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                subtitle: Text(
                  isHealthConnected
                      ? 'Connected to health platform'
                      : 'Apple Health, Google Fit, Samsung Health',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                trailing: isHealthConnected
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(
                              AppSpacing.borderRadiusSmall),
                        ),
                        child: Text(
                          'Connected',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : const Icon(
                        Icons.chevron_right,
                        color: AppColors.textTertiary,
                      ),
                onTap: isHealthConnected
                    ? null
                    : () async {
                        final service = ref.read(healthServiceProvider);
                        final authorized =
                            await service.requestAuthorization();
                        if (authorized) {
                          ref.invalidate(healthDataProvider);
                        }
                      },
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Account section
            Text(
              'Account',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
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
                  ListTile(
                    leading: const Icon(Icons.person_outline_rounded,
                        color: AppColors.textSecondary),
                    title: Text(
                      'Profile',
                      style: AppTypography.bodyLarge.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right,
                        color: AppColors.textTertiary),
                    onTap: () {},
                  ),
                  Divider(
                    height: 1,
                    color: AppColors.border.withValues(alpha: 0.5),
                  ),
                  ListTile(
                    leading: const Icon(Icons.notifications_outlined,
                        color: AppColors.textSecondary),
                    title: Text(
                      'Notifications',
                      style: AppTypography.bodyLarge.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right,
                        color: AppColors.textTertiary),
                    onTap: () {},
                  ),
                  Divider(
                    height: 1,
                    color: AppColors.border.withValues(alpha: 0.5),
                  ),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined,
                        color: AppColors.textSecondary),
                    title: Text(
                      'Privacy',
                      style: AppTypography.bodyLarge.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right,
                        color: AppColors.textTertiary),
                    onTap: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // About section
            Text(
              'About',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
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
                  ListTile(
                    leading: const Icon(Icons.info_outline_rounded,
                        color: AppColors.textSecondary),
                    title: Text(
                      'NutriAI',
                      style: AppTypography.bodyLarge.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    subtitle: Text(
                      'Version 1.0.0',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Divider(
                    height: 1,
                    color: AppColors.border.withValues(alpha: 0.5),
                  ),
                  ListTile(
                    leading: const Icon(Icons.description_outlined,
                        color: AppColors.textSecondary),
                    title: Text(
                      'Licenses',
                      style: AppTypography.bodyLarge.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right,
                        color: AppColors.textTertiary),
                    onTap: () {
                      showLicensePage(
                        context: context,
                        applicationName: 'NutriAI',
                        applicationVersion: '1.0.0',
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final ThemeMode value;
  final ThemeMode groupValue;
  final ValueChanged<ThemeMode> onChanged;

  const _ThemeOptionTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = value == groupValue;
    return ListTile(
      leading: Icon(
        isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: isSelected ? AppColors.primary : AppColors.textTertiary,
      ),
      title: Text(
        title,
        style: AppTypography.bodyLarge.copyWith(
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTypography.caption.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
      onTap: () => onChanged(value),
    );
  }
}
