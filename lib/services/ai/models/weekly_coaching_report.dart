import 'dart:convert';

/// Weekly AI coaching report summarising a user's nutrition and fitness week.
class WeeklyCoachingReport {
  final String narrative;
  final double adherenceScore;
  final List<String> highlights;
  final List<String> improvements;
  final List<String> focusSuggestions;
  final String mainFocus;

  const WeeklyCoachingReport({
    required this.narrative,
    required this.adherenceScore,
    required this.highlights,
    required this.improvements,
    required this.focusSuggestions,
    required this.mainFocus,
  });

  /// Parse the JSON string returned by the AI into a [WeeklyCoachingReport].
  factory WeeklyCoachingReport.fromAIResponse(String jsonString) {
    final Map<String, dynamic> json =
        jsonDecode(jsonString) as Map<String, dynamic>;
    return WeeklyCoachingReport.fromJson(json);
  }

  factory WeeklyCoachingReport.fromJson(Map<String, dynamic> json) {
    return WeeklyCoachingReport(
      narrative: json['narrative'] as String,
      adherenceScore: (json['adherence_score'] as num).toDouble(),
      highlights: (json['highlights'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      improvements: (json['improvements'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      focusSuggestions: (json['focus_suggestions'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      mainFocus: json['main_focus'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'narrative': narrative,
        'adherence_score': adherenceScore,
        'highlights': highlights,
        'improvements': improvements,
        'focus_suggestions': focusSuggestions,
        'main_focus': mainFocus,
      };

  /// Human-friendly adherence label.
  String get adherenceLabel {
    if (adherenceScore >= 0.9) return 'Excellent';
    if (adherenceScore >= 0.75) return 'Good';
    if (adherenceScore >= 0.5) return 'Fair';
    return 'Needs Improvement';
  }
}
