import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../providers/chat_provider.dart';

/// A single chat message bubble.
///
/// User messages are right-aligned with the primary color background.
/// AI messages are left-aligned with a surface color background and
/// an optional expandable reasoning section.
class ChatBubble extends StatefulWidget {
  final ChatMessage message;

  const ChatBubble({super.key, required this.message});

  @override
  State<ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends State<ChatBubble> {
  bool _reasoningExpanded = false;

  String _formatTime(DateTime time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  void _copyMessage() {
    Clipboard.setData(ClipboardData(text: widget.message.content));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Message copied'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.borderRadiusSmall),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUser = widget.message.isUser;
    final hasReasoning = !isUser &&
        widget.message.reasoningContent != null &&
        widget.message.reasoningContent!.isNotEmpty;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: _copyMessage,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78,
          ),
          margin: EdgeInsets.only(
            left: isUser ? AppSpacing.xxl : AppSpacing.md,
            right: isUser ? AppSpacing.md : AppSpacing.xxl,
            bottom: AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment:
                isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              // Main bubble
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm + 2,
                ),
                decoration: BoxDecoration(
                  color: isUser
                      ? AppColors.primary
                      : Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                  borderRadius: BorderRadius.only(
                    topLeft:
                        const Radius.circular(AppSpacing.borderRadiusLarge),
                    topRight:
                        const Radius.circular(AppSpacing.borderRadiusLarge),
                    bottomLeft: Radius.circular(
                      isUser
                          ? AppSpacing.borderRadiusLarge
                          : AppSpacing.borderRadiusSmall,
                    ),
                    bottomRight: Radius.circular(
                      isUser
                          ? AppSpacing.borderRadiusSmall
                          : AppSpacing.borderRadiusLarge,
                    ),
                  ),
                ),
                child: Text(
                  widget.message.content,
                  style: AppTypography.bodyMedium.copyWith(
                    color: isUser
                        ? Colors.white
                        : Theme.of(context).colorScheme.onSurface,
                    height: 1.45,
                  ),
                ),
              ),

              // Reasoning section (AI messages only)
              if (hasReasoning) ...[
                const SizedBox(height: AppSpacing.xs),
                GestureDetector(
                  onTap: () => setState(
                      () => _reasoningExpanded = !_reasoningExpanded),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm + 2,
                      vertical: AppSpacing.xs + 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(
                          AppSpacing.borderRadiusSmall),
                      border: Border.all(
                        color: AppColors.accent.withValues(alpha: 0.15),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.psychology_rounded,
                              size: 14,
                              color: AppColors.accent.withValues(alpha: 0.7),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              'Show reasoning',
                              style: AppTypography.caption.copyWith(
                                color:
                                    AppColors.accent.withValues(alpha: 0.7),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Icon(
                              _reasoningExpanded
                                  ? Icons.expand_less_rounded
                                  : Icons.expand_more_rounded,
                              size: 14,
                              color: AppColors.accent.withValues(alpha: 0.7),
                            ),
                          ],
                        ),
                        if (_reasoningExpanded) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            widget.message.reasoningContent!,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontStyle: FontStyle.italic,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],

              // Timestamp
              Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.xs,
                  left: AppSpacing.xs,
                  right: AppSpacing.xs,
                ),
                child: Text(
                  _formatTime(widget.message.timestamp),
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textTertiary,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
