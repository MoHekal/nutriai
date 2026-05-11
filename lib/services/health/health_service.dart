import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health/health.dart';

class HealthService {
  final Health _health = Health();
  bool _isAuthorized = false;

  Future<bool> requestAuthorization() async {
    final types = [
      HealthDataType.STEPS,
      HealthDataType.ACTIVE_ENERGY_BURNED,
      HealthDataType.DISTANCE_WALKING_RUNNING,
    ];
    final permissions = types.map((_) => HealthDataAccess.READ).toList();

    try {
      _isAuthorized =
          await _health.requestAuthorization(types, permissions: permissions);
      return _isAuthorized;
    } catch (e) {
      return false;
    }
  }

  bool get isAuthorized => _isAuthorized;

  Future<int> getTodaySteps() async {
    if (!_isAuthorized) return 0;
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);

    try {
      final steps = await _health.getTotalStepsInInterval(midnight, now);
      return steps ?? 0;
    } catch (e) {
      return 0;
    }
  }

  Future<double> getTodayCaloriesBurned() async {
    if (!_isAuthorized) return 0;
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);

    try {
      final data = await _health.getHealthDataFromTypes(
        types: [HealthDataType.ACTIVE_ENERGY_BURNED],
        startTime: midnight,
        endTime: now,
      );
      double total = 0;
      for (final point in data) {
        total += (point.value as NumericHealthValue).numericValue.toDouble();
      }
      return total;
    } catch (e) {
      return 0;
    }
  }

  Future<double> getTodayDistanceKm() async {
    if (!_isAuthorized) return 0;
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);

    try {
      final data = await _health.getHealthDataFromTypes(
        types: [HealthDataType.DISTANCE_WALKING_RUNNING],
        startTime: midnight,
        endTime: now,
      );
      double total = 0;
      for (final point in data) {
        total += (point.value as NumericHealthValue).numericValue.toDouble();
      }
      return total / 1000; // meters to km
    } catch (e) {
      return 0;
    }
  }
}

class HealthData {
  final int steps;
  final double caloriesBurned;
  final double distanceKm;
  final bool isConnected;

  const HealthData({
    this.steps = 0,
    this.caloriesBurned = 0,
    this.distanceKm = 0,
    this.isConnected = false,
  });
}

final healthServiceProvider = Provider<HealthService>((ref) => HealthService());

final healthDataProvider = FutureProvider<HealthData>((ref) async {
  final service = ref.read(healthServiceProvider);
  if (!service.isAuthorized) {
    return const HealthData();
  }
  final steps = await service.getTodaySteps();
  final calories = await service.getTodayCaloriesBurned();
  final distance = await service.getTodayDistanceKm();
  return HealthData(
    steps: steps,
    caloriesBurned: calories,
    distanceKm: distance,
    isConnected: true,
  );
});
