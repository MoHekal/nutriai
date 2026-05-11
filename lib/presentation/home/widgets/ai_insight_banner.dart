import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/ai_insight_card.dart';

class AIInsightBanner extends StatelessWidget {
  final String title;
  final String message;
  final String? type;
  final VoidCallback? onDismiss;
  final VoidCallback? onTap;

  const AIInsightBanner({
    super.key,
    required this.title,
    required this.message,
    this.type,
    this.onDismiss,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.accent.withValues(alpha: 0.06),
            AppColors.primary.withValues(alpha: 0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
      ),
      child: AIInsightCard(
        title: title,
        message: message,
        type: type,
        onDismiss: onDismiss,
        onTap: onTap,
      ),
    );
  }
}
