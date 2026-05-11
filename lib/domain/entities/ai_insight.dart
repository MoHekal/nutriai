import 'package:equatable/equatable.dart';

enum InsightType {
  nutritionTip,
  workoutSuggestion,
  goalAlert,
  streak,
  pattern,
  warning,
  achievement,
  weeklySummary,
}

enum InsightStatus { unread, read, dismissed }

class AIInsight extends Equatable {
  final String id;
  final String userId;
  final InsightType type;
  final String title;
  final String message;
  final int priority;
  final DateTime? relatedDate;
  final String? actionUrl;
  final Map<String, dynamic> metadata;
  final InsightStatus status;
  final DateTime createdAt;
  final DateTime? readAt;
  final DateTime? dismissedAt;

  const AIInsight({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.message,
    this.priority = 0,
    this.relatedDate,
    this.actionUrl,
    this.metadata = const {},
    this.status = InsightStatus.unread,
    required this.createdAt,
    this.readAt,
    this.dismissedAt,
  });

  /// Whether the insight has not been seen by the user.
  bool get isUnread => status == InsightStatus.unread;

  /// Whether the insight has been explicitly dismissed.
  bool get isDismissed => status == InsightStatus.dismissed;

  /// Whether the insight is actionable (has a URL the user can navigate to).
  bool get isActionable => actionUrl != null && actionUrl!.isNotEmpty;

  /// Whether this is a high-priority insight (priority >= 8 on a 0-10 scale).
  bool get isHighPriority => priority >= 8;

  /// Returns a copy marked as read with the current timestamp.
  AIInsight markAsRead(DateTime now) {
    return copyWith(
      status: InsightStatus.read,
      readAt: now,
    );
  }

  /// Returns a copy marked as dismissed with the current timestamp.
  AIInsight dismiss(DateTime now) {
    return copyWith(
      status: InsightStatus.dismissed,
      dismissedAt: now,
    );
  }

  AIInsight copyWith({
    String? id,
    String? userId,
    InsightType? type,
    String? title,
    String? message,
    int? priority,
    DateTime? relatedDate,
    String? actionUrl,
    Map<String, dynamic>? metadata,
    InsightStatus? status,
    DateTime? createdAt,
    DateTime? readAt,
    DateTime? dismissedAt,
  }) {
    return AIInsight(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      priority: priority ?? this.priority,
      relatedDate: relatedDate ?? this.relatedDate,
      actionUrl: actionUrl ?? this.actionUrl,
      metadata: metadata ?? this.metadata,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      dismissedAt: dismissedAt ?? this.dismissedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        type,
        title,
        message,
        priority,
        relatedDate,
        actionUrl,
        metadata,
        status,
        createdAt,
        readAt,
        dismissedAt,
      ];
}
