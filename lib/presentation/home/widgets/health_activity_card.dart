import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../services/health/health_service.dart';

class HealthActivityCard extends ConsumerWidget {
  const HealthActivityCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthAsync = ref.watch(healthDataProvider);

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.5),
        ),
      ),
      child: healthAsync.when(
        data: (data) {
          if (!data.isConnected) {
            return _buildDisconnected(context, ref);
          }
          return _buildConnected(context, data);
        },
        loading: () => _buildDisconnected(context, ref),
        error: (_, __) => _buildDisconnected(context, ref),
      ),
    );
  }

  Widget _buildDisconnected(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.favorite_rounded,
              color: AppColors.error,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Health & Activity',
              style: AppTypography.labelLarge.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Connect to Apple Health, Google Fit, or Samsung Health to track your steps, calories burned, and distance.',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () async {
              final service = ref.read(healthServiceProvider);
              final authorized = await service.requestAuthorization();
              if (authorized) {
                ref.invalidate(healthDataProvider);
              }
            },
            icon: const Icon(Icons.link_rounded, size: 18),
            label: const Text('Connect Health'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConnected(BuildContext context, HealthData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.favorite_rounded,
              color: AppColors.success,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Health & Activity',
              style: AppTypography.labelLarge.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius:
                    BorderRadius.circular(AppSpacing.borderRadiusSmall),
              ),
              child: Text(
                'Connected',
                style: AppTypography.caption.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _HealthStat(
                icon: Icons.directions_walk_rounded,
                color: AppColors.primary,
                value: _formatNumber(data.steps),
                label: 'steps',
              ),
            ),
            Expanded(
              child: _HealthStat(
                icon: Icons.local_fire_department_rounded,
                color: AppColors.calories,
                value: data.caloriesBurned.round().toString(),
                label: 'kcal burned',
              ),
            ),
            Expanded(
              child: _HealthStat(
                icon: Icons.route_rounded,
                color: AppColors.accent,
                value: data.distanceKm.toStringAsFixed(1),
                label: 'km',
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000) {
      final thousands = number ~/ 1000;
      final remainder = (number % 1000) ~/ 100;
      if (remainder > 0) {
        return '$thousands,${(number % 1000).toString().padLeft(3, '0')}';
      }
      return '$thousands,000';
    }
    return number.toString();
  }
}

class _HealthStat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _HealthStat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: AppSpacing.xs),
        Text(
          value,
          style: AppTypography.numberSmall.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
