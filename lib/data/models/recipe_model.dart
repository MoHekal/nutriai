import '../../domain/entities/nutrition_info.dart';
import '../../domain/entities/recipe.dart';
import '../../domain/entities/user.dart';

/// Data model for the Supabase `recipes` table.
class RecipeModel {
  final String id;
  final String userId;
  final String recipeTitle;
  final String? description;
  final List<Map<String, dynamic>> ingredientsJson;
  final List<Map<String, dynamic>> instructionsJson;
  final double? totalCalories;
  final double? totalProtein;
  final double? totalCarbs;
  final double? totalFat;
  final int? servings;
  final int? prepTimeMin;
  final int? cookTimeMin;
  final String? targetGoal;
  final List<String> tags;
  final String? whyRecommended;
  final bool isAiGenerated;
  final String? imageUrl;
  final DateTime createdAt;

  const RecipeModel({
    required this.id,
    required this.userId,
    required this.recipeTitle,
    this.description,
    this.ingredientsJson = const [],
    this.instructionsJson = const [],
    this.totalCalories,
    this.totalProtein,
    this.totalCarbs,
    this.totalFat,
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

  // ---------------------------------------------------------------------------
  // JSON
  // ---------------------------------------------------------------------------

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      recipeTitle: json['recipe_title'] as String? ?? '',
      description: json['description'] as String?,
      ingredientsJson: _parseJsonList(json['ingredients_json']),
      instructionsJson: _parseJsonList(json['instructions_json']),
      totalCalories: (json['total_calories'] as num?)?.toDouble(),
      totalProtein: (json['total_protein'] as num?)?.toDouble(),
      totalCarbs: (json['total_carbs'] as num?)?.toDouble(),
      totalFat: (json['total_fat'] as num?)?.toDouble(),
      servings: json['servings'] as int?,
      prepTimeMin: json['prep_time_min'] as int?,
      cookTimeMin: json['cook_time_min'] as int?,
      targetGoal: json['target_goal'] as String?,
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      whyRecommended: json['why_recommended'] as String?,
      isAiGenerated: json['is_ai_generated'] as bool? ?? false,
      imageUrl: json['image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'recipe_title': recipeTitle,
      'description': description,
      'ingredients_json': ingredientsJson,
      'instructions_json': instructionsJson,
      'total_calories': totalCalories,
      'total_protein': totalProtein,
      'total_carbs': totalCarbs,
      'total_fat': totalFat,
      'servings': servings,
      'prep_time_min': prepTimeMin,
      'cook_time_min': cookTimeMin,
      'target_goal': targetGoal,
      'tags': tags,
      'why_recommended': whyRecommended,
      'is_ai_generated': isAiGenerated,
      'image_url': imageUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // ---------------------------------------------------------------------------
  // Entity conversion
  // ---------------------------------------------------------------------------

  Recipe toEntity() {
    NutritionInfo? nutrition;
    if (totalCalories != null ||
        totalProtein != null ||
        totalCarbs != null ||
        totalFat != null) {
      nutrition = NutritionInfo(
        calories: totalCalories ?? 0,
        proteinG: totalProtein ?? 0,
        carbsG: totalCarbs ?? 0,
        fatG: totalFat ?? 0,
      );
    }

    return Recipe(
      id: id,
      userId: userId,
      title: recipeTitle,
      description: description,
      ingredients: ingredientsJson,
      instructions: instructionsJson,
      totalNutrition: nutrition,
      servings: servings,
      prepTimeMin: prepTimeMin,
      cookTimeMin: cookTimeMin,
      targetGoal: _parseGoalType(targetGoal),
      tags: tags,
      whyRecommended: whyRecommended,
      isAiGenerated: isAiGenerated,
      imageUrl: imageUrl,
      createdAt: createdAt,
    );
  }

  static RecipeModel fromEntity(Recipe entity) {
    return RecipeModel(
      id: entity.id,
      userId: entity.userId,
      recipeTitle: entity.title,
      description: entity.description,
      ingredientsJson: entity.ingredients,
      instructionsJson: entity.instructions,
      totalCalories: entity.totalNutrition?.calories,
      totalProtein: entity.totalNutrition?.proteinG,
      totalCarbs: entity.totalNutrition?.carbsG,
      totalFat: entity.totalNutrition?.fatG,
      servings: entity.servings,
      prepTimeMin: entity.prepTimeMin,
      cookTimeMin: entity.cookTimeMin,
      targetGoal: entity.targetGoal?.name,
      tags: entity.tags,
      whyRecommended: entity.whyRecommended,
      isAiGenerated: entity.isAiGenerated,
      imageUrl: entity.imageUrl,
      createdAt: entity.createdAt,
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  static List<Map<String, dynamic>> _parseJsonList(dynamic value) {
    if (value == null) return const [];
    if (value is List) {
      return value
          .map((e) =>
              e is Map<String, dynamic> ? e : <String, dynamic>{})
          .toList();
    }
    return const [];
  }

  static GoalType? _parseGoalType(String? value) {
    if (value == null) return null;
    return GoalType.values.cast<GoalType?>().firstWhere(
          (e) => e!.name == value,
          orElse: () => null,
        );
  }
}
