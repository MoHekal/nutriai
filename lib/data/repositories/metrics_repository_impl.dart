import '../../domain/entities/body_metric.dart';
import '../../domain/entities/daily_summary.dart';
import '../../domain/entities/nutrition_info.dart';
import '../../domain/repositories/metrics_repository.dart';
import '../datasources/remote/metrics_remote_source.dart';
import '../models/body_metric_model.dart';

/// Concrete implementation of [MetricsRepository] backed by Supabase.
class MetricsRepositoryImpl implements MetricsRepository {
  final MetricsRemoteSource _metricsRemoteSource;

  MetricsRepositoryImpl({required MetricsRemoteSource metricsRemoteSource})
      : _metricsRemoteSource = metricsRemoteSource;

  @override
  Future<BodyMetric> logBodyMetric(BodyMetric metric) async {
    try {
      final model = BodyMetricModel.fromEntity(metric);
      final result = await _metricsRemoteSource.insertBodyMetric(model);
      return result.toEntity();
    } catch (e) {
      throw Exception('Failed to log body metric: $e');
    }
  }

  @override
  Future<List<BodyMetric>> getMetricsForRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    try {
      final models =
          await _metricsRemoteSource.getMetricsForRange(userId, start, end);
      return models.map((m) => m.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to fetch metrics for range: $e');
    }
  }

  @override
  Future<BodyMetric?> getLatestMetric(String userId) async {
    try {
      final model = await _metricsRemoteSource.getLatestMetric(userId);
      return model?.toEntity();
    } catch (e) {
      throw Exception('Failed to fetch latest metric: $e');
    }
  }

  @override
  Future<DailySummary> getDailySummary(String userId, DateTime date) async {
    try {
      final model =
          await _metricsRemoteSource.getDailySummary(userId, date);
      return model.toEntity();
    } catch (e) {
      throw Exception('Failed to fetch daily summary: $e');
    }
  }

  @override
  Future<List<DailySummary>> getWeeklySummaries(
    String userId,
    DateTime weekStart,
  ) async {
    try {
      final models =
          await _metricsRemoteSource.getWeeklySummaries(userId, weekStart);
      return models.map((m) => m.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to fetch weekly summaries: $e');
    }
  }

  @override
  Future<NutritionInfo> getTodayTotals(String userId) async {
    try {
      final data = await _metricsRemoteSource.getTodayTotals(userId);
      return NutritionInfo(
        calories: (data['total_calories'] as num?)?.toDouble() ?? 0,
        proteinG: (data['total_protein'] as num?)?.toDouble() ?? 0,
        carbsG: (data['total_carbs'] as num?)?.toDouble() ?? 0,
        fatG: (data['total_fat'] as num?)?.toDouble() ?? 0,
        fiberG: (data['total_fiber'] as num?)?.toDouble(),
        sugarG: (data['total_sugar'] as num?)?.toDouble(),
      );
    } catch (e) {
      throw Exception('Failed to fetch today totals: $e');
    }
  }
}
