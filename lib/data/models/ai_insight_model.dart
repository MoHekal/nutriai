import '../../domain/entities/ai_insight.dart';

/// Data model for the Supabase `ai_insights` table.
class AIInsightModel {
  final String id;
  final String userId;
  final String insightType;
  final String title;
  final String message;
  final int priority;
  final DateTime? relatedDate;
  final String? actionUrl;
  final Map<String, dynamic> metadata;
  final String status;
  final DateTime createdAt;
  final DateTime? readAt;
  final DateTime? dismissedAt;

  const AIInsightModel({
    required this.id,
    required this.userId,
    required this.insightType,
    required this.title,
    required this.message,
    this.priority = 0,
    this.relatedDate,
    this.actionUrl,
    this.metadata = const {},
    this.status = 'unread',
    required this.createdAt,
    this.readAt,
    this.dismissedAt,
  });

  // ---------------------------------------------------------------------------
  // JSON
  // ---------------------------------------------------------------------------

  factory AIInsightModel.fromJson(Map<String, dynamic> json) {
    return AIInsightModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      insightType: json['insight_type'] as String? ?? 'nutritionTip',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      priority: json['priority'] as int? ?? 0,
      relatedDate: json['related_date'] != null
          ? DateTime.parse(json['related_date'] as String)
          : null,
      actionUrl: json['action_url'] as String?,
      metadata: (json['metadata'] as Map<String, dynamic>?) ?? const {},
      status: json['status'] as String? ?? 'unread',
      createdAt: DateTime.parse(json['created_at'] as String),
      readAt: json['read_at'] != null
          ? DateTime.parse(json['read_at'] as String)
          : null,
      dismissedAt: json['dismissed_at'] != null
          ? DateTime.parse(json['dismissed_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'insight_type': insightType,
      'title': title,
      'message': message,
      'priority': priority,
      'related_date': relatedDate?.toIso8601String(),
      'action_url': actionUrl,
      'metadata': metadata,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'read_at': readAt?.toIso8601String(),
      'dismissed_at': dismissedAt?.toIso8601String(),
    };
  }

  // ---------------------------------------------------------------------------
  // Entity conversion
  // ---------------------------------------------------------------------------

  AIInsight toEntity() {
    return AIInsight(
      id: id,
      userId: userId,
      type: _parseInsightType(insightType),
      title: title,
      message: message,
      priority: priority,
      relatedDate: relatedDate,
      actionUrl: actionUrl,
      metadata: metadata,
      status: _parseInsightStatus(status),
      createdAt: createdAt,
      readAt: readAt,
      dismissedAt: dismissedAt,
    );
  }

  static AIInsightModel fromEntity(AIInsight entity) {
    return AIInsightModel(
      id: entity.id,
      userId: entity.userId,
      insightType: entity.type.name,
      title: entity.title,
      message: entity.message,
      priority: entity.priority,
      relatedDate: entity.relatedDate,
      actionUrl: entity.actionUrl,
      metadata: entity.metadata,
      status: entity.status.name,
      createdAt: entity.createdAt,
      readAt: entity.readAt,
      dismissedAt: entity.dismissedAt,
    );
  }

  // ---------------------------------------------------------------------------
  // Enum helpers
  // ---------------------------------------------------------------------------

  static InsightType _parseInsightType(String value) {
    return InsightType.values.cast<InsightType?>().firstWhere(
              (e) => e!.name == value,
              orElse: () => null,
            ) ??
        InsightType.nutritionTip;
  }

  static InsightStatus _parseInsightStatus(String value) {
    return InsightStatus.values.cast<InsightStatus?>().firstWhere(
              (e) => e!.name == value,
              orElse: () => null,
            ) ??
        InsightStatus.unread;
  }
}
