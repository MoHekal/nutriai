import 'package:equatable/equatable.dart';

import 'nutrition_info.dart';

class DailySummary extends Equatable {
  final String id;
  final String userId;
  final DateTime date;
  final NutritionInfo totalNutrition;
  final int totalSteps;
  final int totalWorkoutMinutes;
  final int totalCaloriesBurned;
  final int mealsLogged;
  final int waterMl;
  final double? adherenceScore;
  final double? calorieAdherence;
  final double? proteinAdherence;

  const DailySummary({
    required this.id,
    required this.userId,
    required this.date,
    required this.totalNutrition,
    this.totalSteps = 0,
    this.totalWorkoutMinutes = 0,
    this.totalCaloriesBurned = 0,
    this.mealsLogged = 0,
    this.waterMl = 0,
    this.adherenceScore,
    this.calorieAdherence,
    this.proteinAdherence,
  });

  /// Water intake in litres.
  double get waterLitres => waterMl / 1000;

  /// Whether any meals were logged on this day.
  bool get hasMeals => mealsLogged > 0;

  /// Whether any workout was logged on this day.
  bool get hasWorkouts => totalWorkoutMinutes > 0;

  /// Whether the summary contains no meaningful activity data.
  bool get isEmpty =>
      totalNutrition.isEmpty &&
      totalSteps == 0 &&
      totalWorkoutMinutes == 0 &&
      mealsLogged == 0 &&
      waterMl == 0;

  DailySummary copyWith({
    String? id,
    String? userId,
    DateTime? date,
    NutritionInfo? totalNutrition,
    int? totalSteps,
    int? totalWorkoutMinutes,
    int? totalCaloriesBurned,
    int? mealsLogged,
    int? waterMl,
    double? adherenceScore,
    double? calorieAdherence,
    double? proteinAdherence,
  }) {
    return DailySummary(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      totalNutrition: totalNutrition ?? this.totalNutrition,
      totalSteps: totalSteps ?? this.totalSteps,
      totalWorkoutMinutes: totalWorkoutMinutes ?? this.totalWorkoutMinutes,
      totalCaloriesBurned: totalCaloriesBurned ?? this.totalCaloriesBurned,
      mealsLogged: mealsLogged ?? this.mealsLogged,
      waterMl: waterMl ?? this.waterMl,
      adherenceScore: adherenceScore ?? this.adherenceScore,
      calorieAdherence: calorieAdherence ?? this.calorieAdherence,
      proteinAdherence: proteinAdherence ?? this.proteinAdherence,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        date,
        totalNutrition,
        totalSteps,
        totalWorkoutMinutes,
        totalCaloriesBurned,
        mealsLogged,
        waterMl,
        adherenceScore,
        calorieAdherence,
        proteinAdherence,
      ];
}
