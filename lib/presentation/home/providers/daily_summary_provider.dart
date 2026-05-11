import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/daily_summary.dart';
import '../../../domain/entities/nutrition_info.dart';

final dailySummaryProvider = Provider<DailySummary>((ref) {
  return DailySummary(
    id: 'mock-summary-1',
    userId: 'mock-user',
    date: DateTime.now(),
    totalNutrition: const NutritionInfo(
      calories: 1680,
      proteinG: 112,
      carbsG: 185,
      fatG: 58,
      fiberG: 22,
      sugarG: 45,
    ),
    totalSteps: 7842,
    totalWorkoutMinutes: 45,
    totalCaloriesBurned: 320,
    mealsLogged: 3,
    waterMl: 2200,
    adherenceScore: 82,
    calorieAdherence: 0.84,
    proteinAdherence: 0.89,
  );
});

final dailyTargetCaloriesProvider = Provider<int>((ref) => 2100);
final dailyTargetProteinProvider = Provider<int>((ref) => 140);
final dailyTargetCarbsProvider = Provider<int>((ref) => 230);
final dailyTargetFatProvider = Provider<int>((ref) => 70);
final currentStreakProvider = Provider<int>((ref) => 12);
