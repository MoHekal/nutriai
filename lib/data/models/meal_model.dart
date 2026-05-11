import '../../domain/entities/meal.dart';
import '../../domain/entities/nutrition_info.dart';
import 'meal_item_model.dart';

/// Data model for the Supabase `meals` table.
class MealModel {
  final String id;
  final String userId;
  final DateTime loggedAt;
  final String mealType;
  final String? rawInputText;
  final String? photoUrl;
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;
  final double? totalFiber;
  final double? totalSugar;
  final double? confidenceScore;
  final String sourceType;
  final String? notes;
  final String? recipeId;
  final DateTime createdAt;

  /// Optional nested meal items (populated when fetched with a select join).
  final List<MealItemModel>? items;

  const MealModel({
    required this.id,
    required this.userId,
    required this.loggedAt,
    required this.mealType,
    this.rawInputText,
    this.photoUrl,
    this.totalCalories = 0,
    this.totalProtein = 0,
    this.totalCarbs = 0,
    this.totalFat = 0,
    this.totalFiber,
    this.totalSugar,
    this.confidenceScore,
    this.sourceType = 'manual',
    this.notes,
    this.recipeId,
    required this.createdAt,
    this.items,
  });

  // ---------------------------------------------------------------------------
  // JSON
  // ---------------------------------------------------------------------------

  factory MealModel.fromJson(Map<String, dynamic> json) {
    List<MealItemModel>? parsedItems;
    if (json['meal_items'] is List) {
      parsedItems = (json['meal_items'] as List<dynamic>)
          .map((e) => MealItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return MealModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      loggedAt: DateTime.parse(json['logged_at'] as String),
      mealType: json['meal_type'] as String? ?? 'snack',
      rawInputText: json['raw_input_text'] as String?,
      photoUrl: json['photo_url'] as String?,
      totalCalories: (json['total_calories'] as num?)?.toDouble() ?? 0,
      totalProtein: (json['total_protein'] as num?)?.toDouble() ?? 0,
      totalCarbs: (json['total_carbs'] as num?)?.toDouble() ?? 0,
      totalFat: (json['total_fat'] as num?)?.toDouble() ?? 0,
      totalFiber: (json['total_fiber'] as num?)?.toDouble(),
      totalSugar: (json['total_sugar'] as num?)?.toDouble(),
      confidenceScore: (json['confidence_score'] as num?)?.toDouble(),
      sourceType: json['source_type'] as String? ?? 'manual',
      notes: json['notes'] as String?,
      recipeId: json['recipe_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      items: parsedItems,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'logged_at': loggedAt.toIso8601String(),
      'meal_type': mealType,
      'raw_input_text': rawInputText,
      'photo_url': photoUrl,
      'total_calories': totalCalories,
      'total_protein': totalProtein,
      'total_carbs': totalCarbs,
      'total_fat': totalFat,
      'total_fiber': totalFiber,
      'total_sugar': totalSugar,
      'confidence_score': confidenceScore,
      'source_type': sourceType,
      'notes': notes,
      'recipe_id': recipeId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // ---------------------------------------------------------------------------
  // Entity conversion
  // ---------------------------------------------------------------------------

  Meal toEntity() {
    return Meal(
      id: id,
      userId: userId,
      type: _parseMealType(mealType),
      loggedAt: loggedAt,
      items: items?.map((e) => e.toEntity()).toList() ?? const [],
      totalNutrition: NutritionInfo(
        calories: totalCalories,
        proteinG: totalProtein,
        carbsG: totalCarbs,
        fatG: totalFat,
        fiberG: totalFiber,
        sugarG: totalSugar,
      ),
      photoUrl: photoUrl,
      notes: notes,
      rawInputText: rawInputText,
      confidenceScore: confidenceScore,
      source: _parseMealSource(sourceType),
      recipeId: recipeId,
    );
  }

  static MealModel fromEntity(Meal entity) {
    return MealModel(
      id: entity.id,
      userId: entity.userId,
      loggedAt: entity.loggedAt,
      mealType: entity.type.name,
      rawInputText: entity.rawInputText,
      photoUrl: entity.photoUrl,
      totalCalories: entity.totalNutrition.calories,
      totalProtein: entity.totalNutrition.proteinG,
      totalCarbs: entity.totalNutrition.carbsG,
      totalFat: entity.totalNutrition.fatG,
      totalFiber: entity.totalNutrition.fiberG,
      totalSugar: entity.totalNutrition.sugarG,
      confidenceScore: entity.confidenceScore,
      sourceType: entity.source.name,
      notes: entity.notes,
      recipeId: entity.recipeId,
      createdAt: DateTime.now(),
      items: entity.items.isNotEmpty
          ? entity.items.map((e) => MealItemModel.fromEntity(e)).toList()
          : null,
    );
  }

  // ---------------------------------------------------------------------------
  // Enum helpers
  // ---------------------------------------------------------------------------

  static MealType _parseMealType(String value) {
    return MealType.values.cast<MealType?>().firstWhere(
              (e) => e!.name == value,
              orElse: () => null,
            ) ??
        MealType.snack;
  }

  static MealSource _parseMealSource(String value) {
    return MealSource.values.cast<MealSource?>().firstWhere(
              (e) => e!.name == value,
              orElse: () => null,
            ) ??
        MealSource.manual;
  }
}
