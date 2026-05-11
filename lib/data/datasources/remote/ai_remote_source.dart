import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/ai_insight_model.dart';
import '../../models/meal_enhancement_model.dart';
import '../../models/meal_item_model.dart';
import '../../models/recipe_model.dart';
import '../../models/weekly_report_model.dart';
import 'supabase_client.dart';

/// Remote data source for AI-powered features: insights, meal parsing,
/// enhancements, weekly reports, and recipes.
class AIRemoteSource {
  final SupabaseClient _client;

  AIRemoteSource({SupabaseClient? client})
      : _client = client ?? supabaseClient;

  // ---------------------------------------------------------------------------
  // Meal parsing (edge functions)
  // ---------------------------------------------------------------------------

  /// Calls the `analyze-meal` edge function with a photo and returns parsed
  /// meal items.
  Future<List<MealItemModel>> parseMealFromPhoto(
    String userId,
    Uint8List imageBytes, {
    String? additionalContext,
  }) async {
    final response = await _client.functions.invoke(
      'analyze-meal',
      body: {
        'user_id': userId,
        'mode': 'photo',
        'image_base64': _encodeBase64(imageBytes),
        if (additionalContext != null) 'context': additionalContext,
      },
    );

    final data = response.data;
    if (data == null || data['items'] == null) {
      return [];
    }

    return (data['items'] as List<dynamic>)
        .map((e) => MealItemModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Calls the `analyze-meal` edge function with a text description and
  /// returns parsed meal items.
  Future<List<MealItemModel>> parseMealFromText(
    String userId,
    String description,
  ) async {
    final response = await _client.functions.invoke(
      'analyze-meal',
      body: {
        'user_id': userId,
        'mode': 'text',
        'description': description,
      },
    );

    final data = response.data;
    if (data == null || data['items'] == null) {
      return [];
    }

    return (data['items'] as List<dynamic>)
        .map((e) => MealItemModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ---------------------------------------------------------------------------
  // Meal enhancements
  // ---------------------------------------------------------------------------

  /// Fetches AI-generated enhancement suggestions for a given meal.
  Future<List<MealEnhancementModel>> enhanceMeal(String mealId) async {
    final response = await _client.functions.invoke(
      'enhance-meal',
      body: {'meal_id': mealId},
    );

    final data = response.data;
    if (data == null || data['enhancements'] == null) {
      return [];
    }

    return (data['enhancements'] as List<dynamic>)
        .map((e) =>
            MealEnhancementModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Fetches stored meal enhancements from the database.
  Future<List<MealEnhancementModel>> getMealEnhancements(
      String mealId) async {
    final rows = await _client
        .from('meal_enhancements')
        .select()
        .eq('meal_id', mealId)
        .order('created_at', ascending: false);

    return (rows as List<dynamic>)
        .map((e) =>
            MealEnhancementModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ---------------------------------------------------------------------------
  // AI Insights
  // ---------------------------------------------------------------------------

  /// Fetches the latest insights for a user.
  Future<List<AIInsightModel>> getInsights(
    String userId, {
    int limit = 10,
  }) async {
    final rows = await _client
        .from('ai_insights')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(limit);

    return (rows as List<dynamic>)
        .map((e) => AIInsightModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Updates the status of an insight (e.g. mark as read / dismissed).
  Future<void> updateInsightStatus(
    String insightId,
    String status, {
    DateTime? readAt,
    DateTime? dismissedAt,
  }) async {
    final updates = <String, dynamic>{'status': status};
    if (readAt != null) updates['read_at'] = readAt.toIso8601String();
    if (dismissedAt != null) {
      updates['dismissed_at'] = dismissedAt.toIso8601String();
    }

    await _client.from('ai_insights').update(updates).eq('id', insightId);
  }

  // ---------------------------------------------------------------------------
  // Weekly reports
  // ---------------------------------------------------------------------------

  /// Fetches the most recent weekly report for a user.
  Future<WeeklyReportModel?> getLatestWeeklyReport(String userId) async {
    final rows = await _client
        .from('weekly_reports')
        .select()
        .eq('user_id', userId)
        .order('week_start', ascending: false)
        .limit(1);

    final list = rows as List<dynamic>;
    if (list.isEmpty) return null;
    return WeeklyReportModel.fromJson(list.first as Map<String, dynamic>);
  }

  /// Fetches a list of weekly reports for a user.
  Future<List<WeeklyReportModel>> getWeeklyReports(
    String userId, {
    int limit = 4,
  }) async {
    final rows = await _client
        .from('weekly_reports')
        .select()
        .eq('user_id', userId)
        .order('week_start', ascending: false)
        .limit(limit);

    return (rows as List<dynamic>)
        .map((e) => WeeklyReportModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Triggers the generation of a new weekly report via an edge function.
  Future<WeeklyReportModel> generateWeeklyReport(String userId) async {
    final response = await _client.functions.invoke(
      'generate-weekly-report',
      body: {'user_id': userId},
    );

    final data = response.data;
    if (data == null) {
      throw Exception('Weekly report generation returned no data.');
    }

    return WeeklyReportModel.fromJson(data as Map<String, dynamic>);
  }

  // ---------------------------------------------------------------------------
  // Recipes
  // ---------------------------------------------------------------------------

  /// Fetches recommended recipes for a user (AI-generated, ordered by
  /// relevance / creation date).
  Future<List<RecipeModel>> getRecommendedRecipes(
    String userId, {
    int limit = 5,
  }) async {
    final rows = await _client
        .from('recipes')
        .select()
        .eq('user_id', userId)
        .eq('is_ai_generated', true)
        .order('created_at', ascending: false)
        .limit(limit);

    return (rows as List<dynamic>)
        .map((e) => RecipeModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Encodes raw bytes to a base64 string for edge function payloads.
  static String _encodeBase64(Uint8List bytes) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
    final buffer = StringBuffer();
    int i = 0;
    while (i < bytes.length) {
      final b0 = bytes[i++];
      final b1 = i < bytes.length ? bytes[i++] : -1;
      final b2 = i < bytes.length ? bytes[i++] : -1;

      buffer.write(chars[b0 >> 2]);
      buffer.write(chars[((b0 & 0x03) << 4) | (b1 == -1 ? 0 : b1 >> 4)]);
      buffer.write(
          b1 == -1 ? '=' : chars[((b1 & 0x0F) << 2) | (b2 == -1 ? 0 : b2 >> 6)]);
      buffer.write(b2 == -1 ? '=' : chars[b2 & 0x3F]);
    }
    return buffer.toString();
  }
}
