import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/body_metric_model.dart';
import '../../models/daily_summary_model.dart';
import 'supabase_client.dart';

/// Remote data source for body metrics and daily summaries backed by the
/// Supabase `body_metrics` and `daily_summaries` tables.
class MetricsRemoteSource {
  final SupabaseClient _client;

  MetricsRemoteSource({SupabaseClient? client})
      : _client = client ?? supabaseClient;

  // ---------------------------------------------------------------------------
  // Body metrics
  // ---------------------------------------------------------------------------

  /// Inserts a new body metric row and returns the stored model.
  Future<BodyMetricModel> insertBodyMetric(BodyMetricModel metric) async {
    final row = await _client
        .from('body_metrics')
        .insert(metric.toJson())
        .select()
        .single();
    return BodyMetricModel.fromJson(row);
  }

  /// Fetches body metrics for a user within a date range (inclusive start,
  /// exclusive end).
  Future<List<BodyMetricModel>> getMetricsForRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    final rows = await _client
        .from('body_metrics')
        .select()
        .eq('user_id', userId)
        .gte('recorded_at', start.toIso8601String())
        .lt('recorded_at', end.toIso8601String())
        .order('recorded_at');

    return (rows as List<dynamic>)
        .map((e) => BodyMetricModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Fetches the most recent body metric entry for a user.
  Future<BodyMetricModel?> getLatestMetric(String userId) async {
    final rows = await _client
        .from('body_metrics')
        .select()
        .eq('user_id', userId)
        .order('recorded_at', ascending: false)
        .limit(1);

    final list = rows as List<dynamic>;
    if (list.isEmpty) return null;
    return BodyMetricModel.fromJson(list.first as Map<String, dynamic>);
  }

  // ---------------------------------------------------------------------------
  // Daily summaries
  // ---------------------------------------------------------------------------

  /// Fetches the daily summary for a specific date.
  Future<DailySummaryModel> getDailySummary(
    String userId,
    DateTime date,
  ) async {
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    final row = await _client
        .from('daily_summaries')
        .select()
        .eq('user_id', userId)
        .eq('summary_date', dateStr)
        .single();

    return DailySummaryModel.fromJson(row);
  }

  /// Fetches daily summaries for a full week starting at [weekStart].
  Future<List<DailySummaryModel>> getWeeklySummaries(
    String userId,
    DateTime weekStart,
  ) async {
    final weekEnd = weekStart.add(const Duration(days: 7));

    final rows = await _client
        .from('daily_summaries')
        .select()
        .eq('user_id', userId)
        .gte('summary_date', weekStart.toIso8601String())
        .lt('summary_date', weekEnd.toIso8601String())
        .order('summary_date');

    return (rows as List<dynamic>)
        .map((e) => DailySummaryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Calls an RPC function that returns the aggregated nutrition totals for
  /// today.
  Future<Map<String, dynamic>> getTodayTotals(String userId) async {
    final result = await _client.rpc(
      'get_today_totals',
      params: {'p_user_id': userId},
    );

    if (result == null) {
      return {
        'total_calories': 0,
        'total_protein': 0,
        'total_carbs': 0,
        'total_fat': 0,
        'total_fiber': 0,
        'total_sugar': 0,
      };
    }

    final data = result is List
        ? (result.isEmpty ? <String, dynamic>{} : result.first as Map<String, dynamic>)
        : result as Map<String, dynamic>;

    return data;
  }
}
