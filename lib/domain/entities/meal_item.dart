import 'package:equatable/equatable.dart';

import 'nutrition_info.dart';

class MealItem extends Equatable {
  final String id;
  final String mealId;
  final String userId;
  final String name;
  final double quantity;
  final String unit;
  final NutritionInfo nutrition;
  final String? barcode;

  const MealItem({
    required this.id,
    required this.mealId,
    required this.userId,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.nutrition,
    this.barcode,
  });

  /// Scaled nutrition based on a different quantity (assuming linear scaling).
  NutritionInfo nutritionForQuantity(double newQuantity) {
    if (quantity == 0) return NutritionInfo.empty;
    return nutrition * (newQuantity / quantity);
  }

  MealItem copyWith({
    String? id,
    String? mealId,
    String? userId,
    String? name,
    double? quantity,
    String? unit,
    NutritionInfo? nutrition,
    String? barcode,
  }) {
    return MealItem(
      id: id ?? this.id,
      mealId: mealId ?? this.mealId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      nutrition: nutrition ?? this.nutrition,
      barcode: barcode ?? this.barcode,
    );
  }

  @override
  List<Object?> get props => [
        id,
        mealId,
        userId,
        name,
        quantity,
        unit,
        nutrition,
        barcode,
      ];
}
