import '../../domain/entities/workout.dart';

/// Data model for the Supabase `workouts` table.
class WorkoutModel {
  final String id;
  final String userId;
  final String workoutType;
  final DateTime startedAt;
  final int durationMin;
  final String intensity;
  final int? caloriesBurned;
  final List<String> muscleGroups;
  final String? notes;
  final String? source;
  final DateTime createdAt;

  const WorkoutModel({
    required this.id,
    required this.userId,
    required this.workoutType,
    required this.startedAt,
    required this.durationMin,
    this.intensity = 'moderate',
    this.caloriesBurned,
    this.muscleGroups = const [],
    this.notes,
    this.source,
    required this.createdAt,
  });

  // ---------------------------------------------------------------------------
  // JSON
  // ---------------------------------------------------------------------------

  factory WorkoutModel.fromJson(Map<String, dynamic> json) {
    return WorkoutModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      workoutType: json['workout_type'] as String? ?? 'other',
      startedAt: DateTime.parse(json['started_at'] as String),
      durationMin: json['duration_min'] as int? ?? 0,
      intensity: json['intensity'] as String? ?? 'moderate',
      caloriesBurned: json['calories_burned'] as int?,
      muscleGroups: (json['muscle_groups'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      notes: json['notes'] as String?,
      source: json['source'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'workout_type': workoutType,
      'started_at': startedAt.toIso8601String(),
      'duration_min': durationMin,
      'intensity': intensity,
      'calories_burned': caloriesBurned,
      'muscle_groups': muscleGroups,
      'notes': notes,
      'source': source,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // ---------------------------------------------------------------------------
  // Entity conversion
  // ---------------------------------------------------------------------------

  Workout toEntity() {
    return Workout(
      id: id,
      userId: userId,
      type: _parseWorkoutType(workoutType),
      startedAt: startedAt,
      durationMinutes: durationMin,
      intensity: _parseIntensity(intensity),
      caloriesBurned: caloriesBurned,
      muscleGroups: muscleGroups,
      notes: notes,
      source: source,
    );
  }

  static WorkoutModel fromEntity(Workout entity) {
    return WorkoutModel(
      id: entity.id,
      userId: entity.userId,
      workoutType: entity.type.name,
      startedAt: entity.startedAt,
      durationMin: entity.durationMinutes,
      intensity: entity.intensity.name,
      caloriesBurned: entity.caloriesBurned,
      muscleGroups: entity.muscleGroups,
      notes: entity.notes,
      source: entity.source,
      createdAt: DateTime.now(),
    );
  }

  // ---------------------------------------------------------------------------
  // Enum helpers
  // ---------------------------------------------------------------------------

  static WorkoutType _parseWorkoutType(String value) {
    return WorkoutType.values.cast<WorkoutType?>().firstWhere(
              (e) => e!.name == value,
              orElse: () => null,
            ) ??
        WorkoutType.other;
  }

  static WorkoutIntensity _parseIntensity(String value) {
    return WorkoutIntensity.values.cast<WorkoutIntensity?>().firstWhere(
              (e) => e!.name == value,
              orElse: () => null,
            ) ??
        WorkoutIntensity.moderate;
  }
}
