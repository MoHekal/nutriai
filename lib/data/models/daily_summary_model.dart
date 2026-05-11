import '../../domain/entities/daily_summary.dart';
import '../../domain/entities/nutrition_info.dart';

/// Data model for the Supabase `daily_summaries` table.
class DailySummaryModel {
  final String id;
  final String userId;
  final DateTime summaryDate;
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;
  final double? totalFiber;
  final int totalSteps;
  final int totalWorkoutMinutes;
  final int totalCaloriesBurned;
  final int mealsLogged;
  final int waterMl;
  final double? adherenceScore;
  final double? calorieAdherence;
  final double? proteinAdherence;
  final DateTime createdAt;

  const DailySummaryModel({
    required this.id,
    required this.userId,
    required this.summaryDate,
    this.totalCalories = 0,
    this.totalProtein = 0,
    this.totalCarbs = 0,
    this.totalFat = 0,
    this.totalFiber,
    this.totalSteps = 0,
    this.totalWorkoutMinutes = 0,
    this.totalCaloriesBurned = 0,
    this.mealsLogged = 0,
    this.waterMl = 0,
    this.adherenceScore,
    this.calorieAdherence,
    this.proteinAdherence,
    required this.createdAt,
  });

  // ---------------------------------------------------------------------------
  // JSON
  // ---------------------------------------------------------------------------

  factory DailySummaryModel.fromJson(Map<String, dynamic> json) {
    return DailySummaryModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      summaryDate: DateTime.parse(json['summary_date'] as String),
      totalCalories: (json['total_calories'] as num?)?.toDouble() ?? 0,
      totalProtein: (json['total_protein'] as num?)?.toDouble() ?? 0,
      totalCarbs: (json['total_carbs'] as num?)?.toDouble() ?? 0,
      totalFat: (json['total_fat'] as num?)?.toDouble() ?? 0,
      totalFiber: (json['total_fiber'] as num?)?.toDouble(),
      totalSteps: json['total_steps'] as int? ?? 0,
      totalWorkoutMinutes: json['total_workout_minutes'] as int? ?? 0,
      totalCaloriesBurned: json['total_calories_burned'] as int? ?? 0,
      mealsLogged: json['meals_logged'] as int? ?? 0,
      waterMl: json['water_ml'] as int? ?? 0,
      adherenceScore: (json['adherence_score'] as num?)?.toDouble(),
      calorieAdherence: (json['calorie_adherence'] as num?)?.toDouble(),
      proteinAdherence: (json['protein_adherence'] as num?)?.toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'summary_date': summaryDate.toIso8601String(),
      'total_calories': totalCalories,
      'total_protein': totalProtein,
      'total_carbs': totalCarbs,
      'total_fat': totalFat,
      'total_fiber': totalFiber,
      'total_steps': totalSteps,
      'total_workout_minutes': totalWorkoutMinutes,
      'total_calories_burned': totalCaloriesBurned,
      'meals_logged': mealsLogged,
      'water_ml': waterMl,
      'adherence_score': adherenceScore,
      'calorie_adherence': calorieAdherence,
      'protein_adherence': proteinAdherence,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // ---------------------------------------------------------------------------
  // Entity conversion
  // ---------------------------------------------------------------------------

  DailySummary toEntity() {
    return DailySummary(
      id: id,
      userId: userId,
      date: summaryDate,
      totalNutrition: NutritionInfo(
        calories: totalCalories,
        proteinG: totalProtein,
        carbsG: totalCarbs,
        fatG: totalFat,
        fiberG: totalFiber,
      ),
      totalSteps: totalSteps,
      totalWorkoutMinutes: totalWorkoutMinutes,
      totalCaloriesBurned: totalCaloriesBurned,
      mealsLogged: mealsLogged,
      waterMl: waterMl,
      adherenceScore: adherenceScore,
      calorieAdherence: calorieAdherence,
      proteinAdherence: proteinAdherence,
    );
  }

  static DailySummaryModel fromEntity(DailySummary entity) {
    return DailySummaryModel(
      id: entity.id,
      userId: entity.userId,
      summaryDate: entity.date,
      totalCalories: entity.totalNutrition.calories,
      totalProtein: entity.totalNutrition.proteinG,
      totalCarbs: entity.totalNutrition.carbsG,
      totalFat: entity.totalNutrition.fatG,
      totalFiber: entity.totalNutrition.fiberG,
      totalSteps: entity.totalSteps,
      totalWorkoutMinutes: entity.totalWorkoutMinutes,
      totalCaloriesBurned: entity.totalCaloriesBurned,
      mealsLogged: entity.mealsLogged,
      waterMl: entity.waterMl,
      adherenceScore: entity.adherenceScore,
      calorieAdherence: entity.calorieAdherence,
      proteinAdherence: entity.proteinAdherence,
      createdAt: DateTime.now(),
    );
  }
}
