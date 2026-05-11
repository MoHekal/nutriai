import 'dart:typed_data';

import '../../domain/entities/ai_insight.dart';
import '../../domain/entities/meal_enhancement.dart';
import '../../domain/entities/meal_item.dart';
import '../../domain/entities/recipe.dart';
import '../../domain/entities/weekly_report.dart';
import '../../domain/repositories/ai_repository.dart';
import '../datasources/remote/ai_remote_source.dart';

/// Concrete implementation of [AIRepository] backed by Supabase edge functions
/// and database tables.
class AIRepositoryImpl implements AIRepository {
  final AIRemoteSource _aiRemoteSource;

  AIRepositoryImpl({required AIRemoteSource aiRemoteSource})
      : _aiRemoteSource = aiRemoteSource;

  @override
  Future<List<MealItem>> parseMealFromPhoto(
    String userId,
    Uint8List imageBytes, {
    String? additionalContext,
  }) async {
    try {
      final models = await _aiRemoteSource.parseMealFromPhoto(
        userId,
        imageBytes,
        additionalContext: additionalContext,
      );
      return models.map((m) => m.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to parse meal from photo: $e');
    }
  }

  @override
  Future<List<MealItem>> parseMealFromText(
    String userId,
    String description,
  ) async {
    try {
      final models =
          await _aiRemoteSource.parseMealFromText(userId, description);
      return models.map((m) => m.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to parse meal from text: $e');
    }
  }

  @override
  Future<List<MealEnhancement>> enhanceMeal(String mealId) async {
    try {
      final models = await _aiRemoteSource.enhanceMeal(mealId);
      return models.map((m) => m.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to enhance meal: $e');
    }
  }

  @override
  Future<List<AIInsight>> getInsights(
    String userId, {
    int limit = 10,
  }) async {
    try {
      final models =
          await _aiRemoteSource.getInsights(userId, limit: limit);
      return models.map((m) => m.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to fetch insights: $e');
    }
  }

  @override
  Future<void> updateInsightStatus(
    String insightId,
    InsightStatus status,
  ) async {
    try {
      DateTime? readAt;
      DateTime? dismissedAt;
      final now = DateTime.now();

      if (status == InsightStatus.read) {
        readAt = now;
      } else if (status == InsightStatus.dismissed) {
        dismissedAt = now;
      }

      await _aiRemoteSource.updateInsightStatus(
        insightId,
        status.name,
        readAt: readAt,
        dismissedAt: dismissedAt,
      );
    } catch (e) {
      throw Exception('Failed to update insight status: $e');
    }
  }

  @override
  Future<WeeklyReport?> getLatestWeeklyReport(String userId) async {
    try {
      final model = await _aiRemoteSource.getLatestWeeklyReport(userId);
      return model?.toEntity();
    } catch (e) {
      throw Exception('Failed to fetch latest weekly report: $e');
    }
  }

  @override
  Future<List<WeeklyReport>> getWeeklyReports(
    String userId, {
    int limit = 4,
  }) async {
    try {
      final models =
          await _aiRemoteSource.getWeeklyReports(userId, limit: limit);
      return models.map((m) => m.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to fetch weekly reports: $e');
    }
  }

  @override
  Future<List<Recipe>> getRecommendedRecipes(
    String userId, {
    int limit = 5,
  }) async {
    try {
      final models =
          await _aiRemoteSource.getRecommendedRecipes(userId, limit: limit);
      return models.map((m) => m.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to fetch recommended recipes: $e');
    }
  }
}
