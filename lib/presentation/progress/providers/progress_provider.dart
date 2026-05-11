import 'package:flutter_riverpod/flutter_riverpod.dart';

class DayData {
  final String dayLabel;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  const DayData({
    required this.dayLabel,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });
}

class WeightEntry {
  final DateTime date;
  final double weightKg;

  const WeightEntry({required this.date, required this.weightKg});
}

class ProgressData {
  final List<DayData> weeklyData;
  final List<WeightEntry> weightHistory;
  final int targetCalories;
  final double startWeight;
  final double currentWeight;
  final double targetWeight;

  const ProgressData({
    required this.weeklyData,
    required this.weightHistory,
    required this.targetCalories,
    required this.startWeight,
    required this.currentWeight,
    required this.targetWeight,
  });
}

final progressProvider = Provider<ProgressData>((ref) {
  final now = DateTime.now();

  return ProgressData(
    targetCalories: 2100,
    startWeight: 82.5,
    currentWeight: 79.8,
    targetWeight: 75.0,
    weeklyData: const [
      DayData(dayLabel: 'Mon', calories: 1980, protein: 135, carbs: 210, fat: 62),
      DayData(dayLabel: 'Tue', calories: 2150, protein: 142, carbs: 225, fat: 71),
      DayData(dayLabel: 'Wed', calories: 1870, protein: 128, carbs: 198, fat: 58),
      DayData(dayLabel: 'Thu', calories: 2050, protein: 138, carbs: 215, fat: 65),
      DayData(dayLabel: 'Fri', calories: 2280, protein: 145, carbs: 240, fat: 78),
      DayData(dayLabel: 'Sat', calories: 1750, protein: 110, carbs: 185, fat: 55),
      DayData(dayLabel: 'Sun', calories: 1920, protein: 130, carbs: 205, fat: 60),
    ],
    weightHistory: List.generate(30, (i) {
      return WeightEntry(
        date: now.subtract(Duration(days: 29 - i)),
        weightKg: 82.5 - (i * 0.09) + (i % 3 == 0 ? 0.2 : -0.1),
      );
    }),
  );
});
