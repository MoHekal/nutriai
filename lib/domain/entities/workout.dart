import 'package:equatable/equatable.dart';

enum WorkoutType {
  strength,
  cardio,
  hiit,
  yoga,
  flexibility,
  sports,
  walking,
  running,
  cycling,
  swimming,
  other,
}

enum WorkoutIntensity { low, moderate, high, extreme }

class Workout extends Equatable {
  final String id;
  final String userId;
  final WorkoutType type;
  final DateTime startedAt;
  final int durationMinutes;
  final WorkoutIntensity intensity;
  final int? caloriesBurned;
  final List<String> muscleGroups;
  final String? notes;
  final String? source;

  const Workout({
    required this.id,
    required this.userId,
    required this.type,
    required this.startedAt,
    required this.durationMinutes,
    this.intensity = WorkoutIntensity.moderate,
    this.caloriesBurned,
    this.muscleGroups = const [],
    this.notes,
    this.source,
  });

  /// Computed end time based on [startedAt] and [durationMinutes].
  DateTime get endedAt => startedAt.add(Duration(minutes: durationMinutes));

  /// Whether this is a cardio-style workout.
  bool get isCardio =>
      type == WorkoutType.cardio ||
      type == WorkoutType.running ||
      type == WorkoutType.cycling ||
      type == WorkoutType.swimming ||
      type == WorkoutType.walking ||
      type == WorkoutType.hiit;

  /// Whether this is a strength-focused workout.
  bool get isStrength => type == WorkoutType.strength;

  Workout copyWith({
    String? id,
    String? userId,
    WorkoutType? type,
    DateTime? startedAt,
    int? durationMinutes,
    WorkoutIntensity? intensity,
    int? caloriesBurned,
    List<String>? muscleGroups,
    String? notes,
    String? source,
  }) {
    return Workout(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      startedAt: startedAt ?? this.startedAt,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      intensity: intensity ?? this.intensity,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      muscleGroups: muscleGroups ?? this.muscleGroups,
      notes: notes ?? this.notes,
      source: source ?? this.source,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        type,
        startedAt,
        durationMinutes,
        intensity,
        caloriesBurned,
        muscleGroups,
        notes,
        source,
      ];
}
