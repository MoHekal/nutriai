import 'package:equatable/equatable.dart';

import 'nutrition_info.dart';
import 'user.dart';

class Recipe extends Equatable {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final List<Map<String, dynamic>> ingredients;
  final List<Map<String, dynamic>> instructions;
  final NutritionInfo? totalNutrition;
  final int? servings;
  final int? prepTimeMin;
  final int? cookTimeMin;
  final GoalType? targetGoal;
  final List<String> tags;
  final String? whyRecommended;
  final bool isAiGenerated;
  final String? imageUrl;
  final DateTime createdAt;

  const Recipe({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    this.ingredients = const [],
    this.instructions = const [],
    this.totalNutrition,
    this.servings,
    this.prepTimeMin,
    this.cookTimeMin,
    this.targetGoal,
    this.tags = const [],
    this.whyRecommended,
    this.isAiGenerated = false,
    this.imageUrl,
    required this.createdAt,
  });

  /// Total time (prep + cook) in minutes, or null if either is missing.
  int? get totalTimeMin {
    if (prepTimeMin == null && cookTimeMin == null) return null;
    return (prepTimeMin ?? 0) + (cookTimeMin ?? 0);
  }

  /// Nutrition per serving, or null if total nutrition or servings is missing.
  NutritionInfo? get nutritionPerServing {
    if (totalNutrition == null || servings == null || servings == 0) {
      return null;
    }
    return totalNutrition! * (1.0 / servings!);
  }

  /// Number of ingredients in this recipe.
  int get ingredientCount => ingredients.length;

  /// Number of instruction steps.
  int get stepCount => instructions.length;

  /// Whether the recipe has an image.
  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;

  /// Whether the recipe has nutrition data.
  bool get hasNutrition => totalNutrition != null;

  Recipe copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    List<Map<String, dynamic>>? ingredients,
    List<Map<String, dynamic>>? instructions,
    NutritionInfo? totalNutrition,
    int? servings,
    int? prepTimeMin,
    int? cookTimeMin,
    GoalType? targetGoal,
    List<String>? tags,
    String? whyRecommended,
    bool? isAiGenerated,
    String? imageUrl,
    DateTime? createdAt,
  }) {
    return Recipe(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      ingredients: ingredients ?? this.ingredients,
      instructions: instructions ?? this.instructions,
      totalNutrition: totalNutrition ?? this.totalNutrition,
      servings: servings ?? this.servings,
      prepTimeMin: prepTimeMin ?? this.prepTimeMin,
      cookTimeMin: cookTimeMin ?? this.cookTimeMin,
      targetGoal: targetGoal ?? this.targetGoal,
      tags: tags ?? this.tags,
      whyRecommended: whyRecommended ?? this.whyRecommended,
      isAiGenerated: isAiGenerated ?? this.isAiGenerated,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        title,
        description,
        ingredients,
        instructions,
        totalNutrition,
        servings,
        prepTimeMin,
        cookTimeMin,
        targetGoal,
        tags,
        whyRecommended,
        isAiGenerated,
        imageUrl,
        createdAt,
      ];
}
