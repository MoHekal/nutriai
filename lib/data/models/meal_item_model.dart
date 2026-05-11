import '../../domain/entities/meal_item.dart';
import '../../domain/entities/nutrition_info.dart';

/// Data model for the Supabase `meal_items` table.
class MealItemModel {
  final String id;
  final String mealId;
  final String userId;
  final String foodName;
  final double quantity;
  final String unit;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double? fiber;
  final double? sugar;
  final String? barcode;
  final DateTime createdAt;

  const MealItemModel({
    required this.id,
    required this.mealId,
    required this.userId,
    required this.foodName,
    required this.quantity,
    required this.unit,
    this.calories = 0,
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
    this.fiber,
    this.sugar,
    this.barcode,
    required this.createdAt,
  });

  // ---------------------------------------------------------------------------
  // JSON
  // ---------------------------------------------------------------------------

  factory MealItemModel.fromJson(Map<String, dynamic> json) {
    return MealItemModel(
      id: json['id'] as String,
      mealId: json['meal_id'] as String,
      userId: json['user_id'] as String,
      foodName: json['food_name'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      unit: json['unit'] as String? ?? 'g',
      calories: (json['calories'] as num?)?.toDouble() ?? 0,
      protein: (json['protein'] as num?)?.toDouble() ?? 0,
      carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
      fat: (json['fat'] as num?)?.toDouble() ?? 0,
      fiber: (json['fiber'] as num?)?.toDouble(),
      sugar: (json['sugar'] as num?)?.toDouble(),
      barcode: json['barcode'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'meal_id': mealId,
      'user_id': userId,
      'food_name': foodName,
      'quantity': quantity,
      'unit': unit,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'fiber': fiber,
      'sugar': sugar,
      'barcode': barcode,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // ---------------------------------------------------------------------------
  // Entity conversion
  // ---------------------------------------------------------------------------

  MealItem toEntity() {
    return MealItem(
      id: id,
      mealId: mealId,
      userId: userId,
      name: foodName,
      quantity: quantity,
      unit: unit,
      nutrition: NutritionInfo(
        calories: calories,
        proteinG: protein,
        carbsG: carbs,
        fatG: fat,
        fiberG: fiber,
        sugarG: sugar,
      ),
      barcode: barcode,
    );
  }

  static MealItemModel fromEntity(MealItem entity) {
    return MealItemModel(
      id: entity.id,
      mealId: entity.mealId,
      userId: entity.userId,
      foodName: entity.name,
      quantity: entity.quantity,
      unit: entity.unit,
      calories: entity.nutrition.calories,
      protein: entity.nutrition.proteinG,
      carbs: entity.nutrition.carbsG,
      fat: entity.nutrition.fatG,
      fiber: entity.nutrition.fiberG,
      sugar: entity.nutrition.sugarG,
      barcode: entity.barcode,
      createdAt: DateTime.now(),
    );
  }
}
