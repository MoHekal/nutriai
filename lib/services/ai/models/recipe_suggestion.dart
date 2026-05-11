import 'dart:convert';

/// A structured recipe suggestion returned by the Recipe Agent.
class RecipeSuggestion {
  final String title;
  final String description;
  final List<Map<String, dynamic>> ingredients;
  final List<String> instructions;
  final double totalCalories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final int prepTimeMin;
  final int cookTimeMin;
  final int servings;
  final String whyRecommended;

  const RecipeSuggestion({
    required this.title,
    required this.description,
    required this.ingredients,
    required this.instructions,
    required this.totalCalories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.prepTimeMin,
    required this.cookTimeMin,
    required this.servings,
    required this.whyRecommended,
  });

  factory RecipeSuggestion.fromJson(Map<String, dynamic> json) {
    return RecipeSuggestion(
      title: json['title'] as String,
      description: json['description'] as String,
      ingredients: (json['ingredients'] as List<dynamic>)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      instructions: (json['instructions'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      totalCalories: (json['total_calories'] as num).toDouble(),
      proteinG: (json['protein_g'] as num).toDouble(),
      carbsG: (json['carbs_g'] as num).toDouble(),
      fatG: (json['fat_g'] as num).toDouble(),
      prepTimeMin: (json['prep_time_min'] as num).toInt(),
      cookTimeMin: (json['cook_time_min'] as num).toInt(),
      servings: (json['servings'] as num).toInt(),
      whyRecommended: json['why_recommended'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'ingredients': ingredients,
        'instructions': instructions,
        'total_calories': totalCalories,
        'protein_g': proteinG,
        'carbs_g': carbsG,
        'fat_g': fatG,
        'prep_time_min': prepTimeMin,
        'cook_time_min': cookTimeMin,
        'servings': servings,
        'why_recommended': whyRecommended,
      };

  /// Parse the JSON string returned by the AI into a list of recipes.
  static List<RecipeSuggestion> fromAIResponse(String jsonString) {
    final decoded = jsonDecode(jsonString);

    // Support both { "recipes": [...] } wrapper and a raw list.
    final List<dynamic> list;
    if (decoded is List) {
      list = decoded;
    } else if (decoded is Map<String, dynamic> &&
        decoded.containsKey('recipes')) {
      list = decoded['recipes'] as List<dynamic>;
    } else {
      throw FormatException(
        'Unexpected JSON structure for RecipeSuggestion: '
        '${jsonString.substring(0, 200)}',
      );
    }

    return list
        .map((e) => RecipeSuggestion.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Total time in minutes (prep + cook).
  int get totalTimeMin => prepTimeMin + cookTimeMin;

  /// Per-serving calorie count.
  double get caloriesPerServing => totalCalories / servings;
}
