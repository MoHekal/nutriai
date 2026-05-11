import 'dart:convert';

/// A single food item parsed from a meal description or photo.
class ParsedFoodItem {
  final String name;
  final double quantity;
  final String unit;
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double? fiberG;
  final double confidence;

  const ParsedFoodItem({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.fiberG,
    required this.confidence,
  });

  factory ParsedFoodItem.fromJson(Map<String, dynamic> json) {
    return ParsedFoodItem(
      name: json['name'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String,
      calories: (json['calories'] as num).toDouble(),
      proteinG: (json['protein_g'] as num).toDouble(),
      carbsG: (json['carbs_g'] as num).toDouble(),
      fatG: (json['fat_g'] as num).toDouble(),
      fiberG: json['fiber_g'] != null
          ? (json['fiber_g'] as num).toDouble()
          : null,
      confidence: (json['confidence'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'calories': calories,
        'protein_g': proteinG,
        'carbs_g': carbsG,
        'fat_g': fatG,
        if (fiberG != null) 'fiber_g': fiberG,
        'confidence': confidence,
      };

  /// Total macros in grams.
  double get totalMacrosG => proteinG + carbsG + fatG;

  /// Whether this item was identified with high confidence (>= 0.8).
  bool get isHighConfidence => confidence >= 0.8;
}

/// Structured result from the Food Parser AI agent.
class ParsedMealResult {
  final List<ParsedFoodItem> items;
  final String? mealDescription;
  final double overallConfidence;

  const ParsedMealResult({
    required this.items,
    this.mealDescription,
    required this.overallConfidence,
  });

  /// Parse the JSON string returned by the AI into a [ParsedMealResult].
  factory ParsedMealResult.fromAIResponse(String jsonString) {
    final Map<String, dynamic> json = jsonDecode(jsonString) as Map<String, dynamic>;
    return ParsedMealResult.fromJson(json);
  }

  factory ParsedMealResult.fromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List<dynamic>)
        .map((e) => ParsedFoodItem.fromJson(e as Map<String, dynamic>))
        .toList();

    return ParsedMealResult(
      items: itemsList,
      mealDescription: json['meal_description'] as String?,
      overallConfidence: (json['overall_confidence'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'items': items.map((e) => e.toJson()).toList(),
        if (mealDescription != null) 'meal_description': mealDescription,
        'overall_confidence': overallConfidence,
      };

  /// Aggregate calories across all items.
  double get totalCalories =>
      items.fold(0.0, (sum, item) => sum + item.calories);

  /// Aggregate protein across all items.
  double get totalProteinG =>
      items.fold(0.0, (sum, item) => sum + item.proteinG);

  /// Aggregate carbs across all items.
  double get totalCarbsG =>
      items.fold(0.0, (sum, item) => sum + item.carbsG);

  /// Aggregate fat across all items.
  double get totalFatG =>
      items.fold(0.0, (sum, item) => sum + item.fatG);

  /// Items the AI was not confident about.
  List<ParsedFoodItem> get lowConfidenceItems =>
      items.where((i) => i.confidence < 0.7).toList();
}
