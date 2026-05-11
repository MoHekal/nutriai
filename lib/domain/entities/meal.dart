import 'package:equatable/equatable.dart';

import 'meal_item.dart';
import 'nutrition_info.dart';

enum MealType { breakfast, lunch, dinner, snack }

enum MealSource { photo, text, barcode, quick, manual, recipe }

class Meal extends Equatable {
  final String id;
  final String userId;
  final MealType type;
  final DateTime loggedAt;
  final List<MealItem> items;
  final NutritionInfo totalNutrition;
  final String? photoUrl;
  final String? notes;
  final String? rawInputText;
  final double? confidenceScore;
  final MealSource source;
  final String? recipeId;

  const Meal({
    required this.id,
    required this.userId,
    required this.type,
    required this.loggedAt,
    this.items = const [],
    required this.totalNutrition,
    this.photoUrl,
    this.notes,
    this.rawInputText,
    this.confidenceScore,
    this.source = MealSource.manual,
    this.recipeId,
  });

  /// Number of individual food items in this meal.
  int get itemCount => items.length;

  /// Whether the meal has no items.
  bool get isEmpty => items.isEmpty;

  bool get isNotEmpty => items.isNotEmpty;

  /// Recalculates total nutrition by summing all item nutrition values.
  NutritionInfo get calculatedNutrition {
    if (items.isEmpty) return totalNutrition;
    return items.fold<NutritionInfo>(
      NutritionInfo.empty,
      (sum, item) => sum + item.nutrition,
    );
  }

  /// Whether the meal was AI-assisted (photo, text, or barcode).
  bool get isAiAssisted =>
      source == MealSource.photo ||
      source == MealSource.text ||
      source == MealSource.barcode;

  Meal copyWith({
    String? id,
    String? userId,
    MealType? type,
    DateTime? loggedAt,
    List<MealItem>? items,
    NutritionInfo? totalNutrition,
    String? photoUrl,
    String? notes,
    String? rawInputText,
    double? confidenceScore,
    MealSource? source,
    String? recipeId,
  }) {
    return Meal(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      loggedAt: loggedAt ?? this.loggedAt,
      items: items ?? this.items,
      totalNutrition: totalNutrition ?? this.totalNutrition,
      photoUrl: photoUrl ?? this.photoUrl,
      notes: notes ?? this.notes,
      rawInputText: rawInputText ?? this.rawInputText,
      confidenceScore: confidenceScore ?? this.confidenceScore,
      source: source ?? this.source,
      recipeId: recipeId ?? this.recipeId,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        type,
        loggedAt,
        items,
        totalNutrition,
        photoUrl,
        notes,
        rawInputText,
        confidenceScore,
        source,
        recipeId,
      ];
}
