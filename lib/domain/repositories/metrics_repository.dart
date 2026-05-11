import '../entities/body_metric.dart';
import '../entities/daily_summary.dart';
import '../entities/nutrition_info.dart';

abstract class MetricsRepository {
  Future<BodyMetric> logBodyMetric(BodyMetric metric);

  Future<List<BodyMetric>> getMetricsForRange(
    String userId,
    DateTime start,
    DateTime end,
  );

  Future<BodyMetric?> getLatestMetric(String userId);

  Future<DailySummary> getDailySummary(String userId, DateTime date);

  Future<List<DailySummary>> getWeeklySummaries(
    String userId,
    DateTime weekStart,
  );

  Future<NutritionInfo> getTodayTotals(String userId);
}
