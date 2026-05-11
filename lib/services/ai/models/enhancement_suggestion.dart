import 'dart:convert';

/// A single suggestion for improving or enhancing a meal.
class EnhancementSuggestion {
  final String suggestion;
  final String reason;
  final String? expectedBenefit;
  final String? swapFrom;
  final String? swapTo;
  final double? calorieDelta;
  final double? proteinDelta;

  const EnhancementSuggestion({
    required this.suggestion,
    required this.reason,
    this.expectedBenefit,
    this.swapFrom,
    this.swapTo,
    this.calorieDelta,
    this.proteinDelta,
  });

  factory EnhancementSuggestion.fromJson(Map<String, dynamic> json) {
    return EnhancementSuggestion(
      suggestion: json['suggestion'] as String,
      reason: json['reason'] as String,
      expectedBenefit: json['expected_benefit'] as String?,
      swapFrom: json['swap_from'] as String?,
      swapTo: json['swap_to'] as String?,
      calorieDelta: json['calorie_delta'] != null
          ? (json['calorie_delta'] as num).toDouble()
          : null,
      proteinDelta: json['protein_delta'] != null
          ? (json['protein_delta'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'suggestion': suggestion,
        'reason': reason,
        if (expectedBenefit != null) 'expected_benefit': expectedBenefit,
        if (swapFrom != null) 'swap_from': swapFrom,
        if (swapTo != null) 'swap_to': swapTo,
        if (calorieDelta != null) 'calorie_delta': calorieDelta,
        if (proteinDelta != null) 'protein_delta': proteinDelta,
      };

  /// Parse the JSON string returned by the AI into a list of suggestions.
  static List<EnhancementSuggestion> fromAIResponse(String jsonString) {
    final decoded = jsonDecode(jsonString);

    // Support both { "suggestions": [...] } wrapper and a raw list.
    final List<dynamic> list;
    if (decoded is List) {
      list = decoded;
    } else if (decoded is Map<String, dynamic> &&
        decoded.containsKey('suggestions')) {
      list = decoded['suggestions'] as List<dynamic>;
    } else {
      throw FormatException(
        'Unexpected JSON structure for EnhancementSuggestion: '
        '${jsonString.substring(0, 200)}',
      );
    }

    return list
        .map((e) => EnhancementSuggestion.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Whether this suggestion involves a food swap.
  bool get isSwap => swapFrom != null && swapTo != null;
}
