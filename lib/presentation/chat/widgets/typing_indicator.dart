import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

/// Animated three-dot typing indicator shown while the AI is thinking.
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.xxl,
          bottom: AppSpacing.sm,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 4,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppSpacing.borderRadiusLarge),
            topRight: Radius.circular(AppSpacing.borderRadiusLarge),
            bottomRight: Radius.circular(AppSpacing.borderRadiusLarge),
            bottomLeft: Radius.circular(AppSpacing.borderRadiusSmall),
          ),
        ),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (index) {
                // Stagger the animation for each dot
                final delay = index * 0.2;
                final value = (_controller.value - delay) % 1.0;
                // Map to a bounce curve: 0..0.5 goes up, 0.5..1 goes down
                final bounce =
                    value < 0.5 ? value * 2 : (1.0 - value) * 2;
                final opacity = 0.3 + (bounce * 0.7);

                return Padding(
                  padding: EdgeInsets.only(
                    right: index < 2 ? 4.0 : 0,
                  ),
                  child: Transform.translate(
                    offset: Offset(0, -bounce * 4),
                    child: Opacity(
                      opacity: opacity.clamp(0.0, 1.0),
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.textTertiary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}
