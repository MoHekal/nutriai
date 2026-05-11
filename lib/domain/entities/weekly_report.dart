import 'package:equatable/equatable.dart';

class WeeklyReport extends Equatable {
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

  const WeeklyReport({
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

  /// Duration of the report period in days.
  int get durationDays => weekEnd.difference(weekStart).inDays;

  /// Whether the adherence score meets or exceeds the given [threshold] (0-100).
  bool meetsAdherenceThreshold(double threshold) {
    if (adherenceScore == null) return false;
    return adherenceScore! >= threshold;
  }

  /// Whether the report has a human-readable text summary.
  bool get hasTextSummary => reportText != null && reportText!.isNotEmpty;

  /// Whether there are any highlights to show.
  bool get hasHighlights => highlights.isNotEmpty;

  /// Whether there are any improvement suggestions.
  bool get hasImprovements => improvements.isNotEmpty;

  WeeklyReport copyWith({
    String? id,
    String? userId,
    DateTime? weekStart,
    DateTime? weekEnd,
    Map<String, dynamic>? reportJson,
    String? reportText,
    double? adherenceScore,
    String? mainFocus,
    List<String>? highlights,
    List<String>? improvements,
    DateTime? createdAt,
  }) {
    return WeeklyReport(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      weekStart: weekStart ?? this.weekStart,
      weekEnd: weekEnd ?? this.weekEnd,
      reportJson: reportJson ?? this.reportJson,
      reportText: reportText ?? this.reportText,
      adherenceScore: adherenceScore ?? this.adherenceScore,
      mainFocus: mainFocus ?? this.mainFocus,
      highlights: highlights ?? this.highlights,
      improvements: improvements ?? this.improvements,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        weekStart,
        weekEnd,
        reportJson,
        reportText,
        adherenceScore,
        mainFocus,
        highlights,
        improvements,
        createdAt,
      ];
}
