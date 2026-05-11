import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../providers/water_provider.dart';

class WaterTrackerCard extends ConsumerWidget {
  const WaterTrackerCard({super.key});

  static const Color _waterColor = AppColors.info; // #3B82F6

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final water = ref.watch(waterProvider);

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
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Water Intake',
                style: AppTypography.h4.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Reminder toggle
                  GestureDetector(
                    onTap: () =>
                        ref.read(waterProvider.notifier).toggleReminders(),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.xs + 2),
                      decoration: BoxDecoration(
                        color: water.remindersEnabled
                            ? _waterColor.withValues(alpha: 0.1)
                            : AppColors.surfaceVariant,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.borderRadiusSmall),
                      ),
                      child: Icon(
                        water.remindersEnabled
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_off_rounded,
                        size: 18,
                        color: water.remindersEnabled
                            ? _waterColor
                            : AppColors.textTertiary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  // Undo button
                  GestureDetector(
                    onTap: water.entries.isNotEmpty
                        ? () =>
                            ref.read(waterProvider.notifier).removeLastEntry()
                        : null,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.xs + 2),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.borderRadiusSmall),
                      ),
                      child: Icon(
                        Icons.undo_rounded,
                        size: 18,
                        color: water.entries.isNotEmpty
                            ? AppColors.textSecondary
                            : AppColors.textTertiary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Circular progress + stats
          Row(
            children: [
              // Circular progress indicator
              SizedBox(
                width: 100,
                height: 100,
                child: CustomPaint(
                  painter: _WaterProgressPainter(
                    percentage: water.percentage,
                    waterColor: _waterColor,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${(water.percentage * 100).round()}%',
                          style: AppTypography.numberSmall.copyWith(
                            color: _waterColor,
                          ),
                        ),
                        Icon(
                          Icons.water_drop_rounded,
                          size: 14,
                          color: _waterColor.withValues(alpha: 0.6),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),

              // Stats
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${water.currentMl}',
                            style: AppTypography.numberSmall.copyWith(
                              color:
                                  Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          TextSpan(
                            text: ' / ${water.targetMl} ml',
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${water.glassesConsumed} glasses today',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                    if (water.remindersEnabled) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            size: 12,
                            color: _waterColor.withValues(alpha: 0.7),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            'Reminder every ${water.reminderIntervalMin} min',
                            style: AppTypography.caption.copyWith(
                              color: _waterColor.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Quick-add buttons
          Row(
            children: [
              Expanded(
                child: _QuickAddButton(
                  label: '+150 ml',
                  subtitle: 'Sip',
                  icon: Icons.local_cafe_rounded,
                  onTap: () => ref.read(waterProvider.notifier).addWater(150),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _QuickAddButton(
                  label: '+250 ml',
                  subtitle: 'Glass',
                  icon: Icons.water_drop_rounded,
                  onTap: () => ref.read(waterProvider.notifier).addWater(250),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _QuickAddButton(
                  label: '+500 ml',
                  subtitle: 'Bottle',
                  icon: Icons.local_drink_rounded,
                  onTap: () => ref.read(waterProvider.notifier).addWater(500),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Quick-add button
// ---------------------------------------------------------------------------

class _QuickAddButton extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickAddButton({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: WaterTrackerCard._waterColor.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.sm + 2,
            horizontal: AppSpacing.sm,
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: WaterTrackerCard._waterColor),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                style: AppTypography.labelMedium.copyWith(
                  color: WaterTrackerCard._waterColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                subtitle,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Custom painter for the circular water progress ring
// ---------------------------------------------------------------------------

class _WaterProgressPainter extends CustomPainter {
  final double percentage;
  final Color waterColor;

  _WaterProgressPainter({
    required this.percentage,
    required this.waterColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) - 6;
    const strokeWidth = 8.0;

    // Background track
    final bgPaint = Paint()
      ..color = waterColor.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc with gradient
    final sweepAngle = 2 * math.pi * percentage;
    if (sweepAngle > 0) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final gradientPaint = Paint()
        ..shader = SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: -math.pi / 2 + sweepAngle,
          colors: [
            waterColor.withValues(alpha: 0.6),
            waterColor,
          ],
          stops: const [0.0, 1.0],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        rect,
        -math.pi / 2, // start at top
        sweepAngle,
        false,
        gradientPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WaterProgressPainter oldDelegate) =>
      oldDelegate.percentage != percentage;
}
