import 'package:equatable/equatable.dart';

class Goal extends Equatable {
  final String id;
  final String userId;
  final int dailyCalorieTarget;
  final int dailyProteinTarget;
  final int dailyCarbTarget;
  final int dailyFatTarget;
  final int weeklyWorkoutTarget;
  final bool isActive;
  final DateTime startsAt;
  final DateTime? endsAt;

  const Goal({
    required this.id,
    required this.userId,
    required this.dailyCalorieTarget,
    required this.dailyProteinTarget,
    required this.dailyCarbTarget,
    required this.dailyFatTarget,
    this.weeklyWorkoutTarget = 3,
    this.isActive = true,
    required this.startsAt,
    this.endsAt,
  });

  /// Total daily macro grams target (protein + carbs + fat).
  int get totalDailyMacroTargetG =>
      dailyProteinTarget + dailyCarbTarget + dailyFatTarget;

  /// Whether this goal has an explicit end date.
  bool get isOpenEnded => endsAt == null;

  /// Whether the goal period covers the given [date].
  bool coversDate(DateTime date) {
    if (date.isBefore(startsAt)) return false;
    if (endsAt != null && date.isAfter(endsAt!)) return false;
    return true;
  }

  Goal copyWith({
    String? id,
    String? userId,
    int? dailyCalorieTarget,
    int? dailyProteinTarget,
    int? dailyCarbTarget,
    int? dailyFatTarget,
    int? weeklyWorkoutTarget,
    bool? isActive,
    DateTime? startsAt,
    DateTime? endsAt,
  }) {
    return Goal(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      dailyCalorieTarget: dailyCalorieTarget ?? this.dailyCalorieTarget,
      dailyProteinTarget: dailyProteinTarget ?? this.dailyProteinTarget,
      dailyCarbTarget: dailyCarbTarget ?? this.dailyCarbTarget,
      dailyFatTarget: dailyFatTarget ?? this.dailyFatTarget,
      weeklyWorkoutTarget: weeklyWorkoutTarget ?? this.weeklyWorkoutTarget,
      isActive: isActive ?? this.isActive,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        dailyCalorieTarget,
        dailyProteinTarget,
        dailyCarbTarget,
        dailyFatTarget,
        weeklyWorkoutTarget,
        isActive,
        startsAt,
        endsAt,
      ];
}
