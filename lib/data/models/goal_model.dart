import '../../domain/entities/goal.dart';

/// Data model for the Supabase `goals` table.
class GoalModel {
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
  final DateTime createdAt;
  final DateTime? updatedAt;

  const GoalModel({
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
    required this.createdAt,
    this.updatedAt,
  });

  // ---------------------------------------------------------------------------
  // JSON
  // ---------------------------------------------------------------------------

  factory GoalModel.fromJson(Map<String, dynamic> json) {
    return GoalModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      dailyCalorieTarget: json['daily_calorie_target'] as int? ?? 0,
      dailyProteinTarget: json['daily_protein_target'] as int? ?? 0,
      dailyCarbTarget: json['daily_carb_target'] as int? ?? 0,
      dailyFatTarget: json['daily_fat_target'] as int? ?? 0,
      weeklyWorkoutTarget: json['weekly_workout_target'] as int? ?? 3,
      isActive: json['is_active'] as bool? ?? true,
      startsAt: DateTime.parse(json['starts_at'] as String),
      endsAt: json['ends_at'] != null
          ? DateTime.parse(json['ends_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'daily_calorie_target': dailyCalorieTarget,
      'daily_protein_target': dailyProteinTarget,
      'daily_carb_target': dailyCarbTarget,
      'daily_fat_target': dailyFatTarget,
      'weekly_workout_target': weeklyWorkoutTarget,
      'is_active': isActive,
      'starts_at': startsAt.toIso8601String(),
      if (endsAt != null) 'ends_at': endsAt!.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  // ---------------------------------------------------------------------------
  // Entity conversion
  // ---------------------------------------------------------------------------

  Goal toEntity() {
    return Goal(
      id: id,
      userId: userId,
      dailyCalorieTarget: dailyCalorieTarget,
      dailyProteinTarget: dailyProteinTarget,
      dailyCarbTarget: dailyCarbTarget,
      dailyFatTarget: dailyFatTarget,
      weeklyWorkoutTarget: weeklyWorkoutTarget,
      isActive: isActive,
      startsAt: startsAt,
      endsAt: endsAt,
    );
  }

  static GoalModel fromEntity(Goal entity) {
    return GoalModel(
      id: entity.id,
      userId: entity.userId,
      dailyCalorieTarget: entity.dailyCalorieTarget,
      dailyProteinTarget: entity.dailyProteinTarget,
      dailyCarbTarget: entity.dailyCarbTarget,
      dailyFatTarget: entity.dailyFatTarget,
      weeklyWorkoutTarget: entity.weeklyWorkoutTarget,
      isActive: entity.isActive,
      startsAt: entity.startsAt,
      endsAt: entity.endsAt,
      createdAt: DateTime.now(),
    );
  }
}
