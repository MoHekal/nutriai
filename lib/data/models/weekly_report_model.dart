import '../../domain/entities/weekly_report.dart';

/// Data model for the Supabase `weekly_reports` table.
class WeeklyReportModel {
  final String id;
  final String userId;
  final DateTime weekStart;
  final DateTime weekEnd;
  final Map<String, dynamic> reportJson;
  final String? reportText;
  final double? adherenceScore;
  final String? mainFocus;
  final List<String> highlights;
  final List<String> improvements;
  final DateTime createdAt;

  const WeeklyReportModel({
    required this.id,
    required this.userId,
    required this.weekStart,
    required this.weekEnd,
    this.reportJson = const {},
    this.reportText,
    this.adherenceScore,
    this.mainFocus,
    this.highlights = const [],
    this.improvements = const [],
    required this.createdAt,
  });

  // ---------------------------------------------------------------------------
  // JSON
  // ---------------------------------------------------------------------------

  factory WeeklyReportModel.fromJson(Map<String, dynamic> json) {
    return WeeklyReportModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      weekStart: DateTime.parse(json['week_start'] as String),
      weekEnd: DateTime.parse(json['week_end'] as String),
      reportJson:
          (json['report_json'] as Map<String, dynamic>?) ?? const {},
      reportText: json['report_text'] as String?,
      adherenceScore: (json['adherence_score'] as num?)?.toDouble(),
      mainFocus: json['main_focus'] as String?,
      highlights: (json['highlights'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      improvements: (json['improvements'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'week_start': weekStart.toIso8601String(),
      'week_end': weekEnd.toIso8601String(),
      'report_json': reportJson,
      'report_text': reportText,
      'adherence_score': adherenceScore,
      'main_focus': mainFocus,
      'highlights': highlights,
      'improvements': improvements,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // ---------------------------------------------------------------------------
  // Entity conversion
  // ---------------------------------------------------------------------------

  WeeklyReport toEntity() {
    return WeeklyReport(
      id: id,
      userId: userId,
      weekStart: weekStart,
      weekEnd: weekEnd,
      reportJson: reportJson,
      reportText: reportText,
      adherenceScore: adherenceScore,
      mainFocus: mainFocus,
      highlights: highlights,
      improvements: improvements,
      createdAt: createdAt,
    );
  }

  static WeeklyReportModel fromEntity(WeeklyReport entity) {
    return WeeklyReportModel(
      id: entity.id,
      userId: entity.userId,
      weekStart: entity.weekStart,
      weekEnd: entity.weekEnd,
      reportJson: entity.reportJson,
      reportText: entity.reportText,
      adherenceScore: entity.adherenceScore,
      mainFocus: entity.mainFocus,
      highlights: entity.highlights,
      improvements: entity.improvements,
      createdAt: entity.createdAt,
    );
  }
}
