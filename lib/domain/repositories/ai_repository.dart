import 'dart:typed_data';

import '../entities/ai_insight.dart';
import '../entities/meal_enhancement.dart';
import '../entities/meal_item.dart';
import '../entities/recipe.dart';
import '../entities/weekly_report.dart';

abstract class AIRepository {
  Future<List<MealItem>> parseMealFromPhoto(
    String userId,
    Uint8List imageBytes, {
    String? additionalContext,
  });

  Future<List<MealItem>> parseMealFromText(
    String userId,
    String description,
  );

  Future<List<MealEnhancement>> enhanceMeal(String mealId);

  Future<List<AIInsight>> getInsights(String userId, {int limit = 10});

  Future<void> updateInsightStatus(String insightId, InsightStatus status);

  Future<WeeklyReport?> getLatestWeeklyReport(String userId);

  Future<List<WeeklyReport>> getWeeklyReports(
    String userId, {
    int limit = 4,
  });

  Future<List<Recipe>> getRecommendedRecipes(
    String userId, {
    int limit = 5,
  });
}
