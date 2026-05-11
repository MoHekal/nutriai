import '../../domain/entities/user.dart';

/// Data model for the Supabase `users` table.
///
/// Handles JSON serialisation and conversion to/from the domain [User] entity.
class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String? avatarUrl;
  final int? age;
  final String? sex;
  final double? heightCm;
  final double? weightKg;
  final String? goalType;
  final String? activityLevel;
  final String? dietType;
  final List<String> allergies;
  final bool onboardingCompleted;
  final String timezone;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.avatarUrl,
    this.age,
    this.sex,
    this.heightCm,
    this.weightKg,
    this.goalType,
    this.activityLevel,
    this.dietType,
    this.allergies = const [],
    this.onboardingCompleted = false,
    required this.timezone,
    required this.createdAt,
    this.updatedAt,
  });

  // ---------------------------------------------------------------------------
  // JSON
  // ---------------------------------------------------------------------------

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      age: json['age'] as int?,
      sex: json['sex'] as String?,
      heightCm: (json['height_cm'] as num?)?.toDouble(),
      weightKg: (json['weight_kg'] as num?)?.toDouble(),
      goalType: json['goal_type'] as String?,
      activityLevel: json['activity_level'] as String?,
      dietType: json['diet_type'] as String?,
      allergies: (json['allergies'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      onboardingCompleted: json['onboarding_completed'] as bool? ?? false,
      timezone: json['timezone'] as String? ?? 'UTC',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'avatar_url': avatarUrl,
      'age': age,
      'sex': sex,
      'height_cm': heightCm,
      'weight_kg': weightKg,
      'goal_type': goalType,
      'activity_level': activityLevel,
      'diet_type': dietType,
      'allergies': allergies,
      'onboarding_completed': onboardingCompleted,
      'timezone': timezone,
      'created_at': createdAt.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  // ---------------------------------------------------------------------------
  // Entity conversion
  // ---------------------------------------------------------------------------

  User toEntity() {
    return User(
      id: id,
      email: email,
      displayName: fullName,
      avatarUrl: avatarUrl,
      age: age,
      gender: _parseGender(sex),
      heightCm: heightCm,
      weightKg: weightKg,
      goalType: _parseGoalType(goalType),
      activityLevel: _parseActivityLevel(activityLevel),
      dietType: _parseDietaryPreference(dietType),
      allergies: allergies,
      onboardingCompleted: onboardingCompleted,
      timezone: timezone,
      createdAt: createdAt,
    );
  }

  static UserModel fromEntity(User entity) {
    return UserModel(
      id: entity.id,
      email: entity.email,
      fullName: entity.displayName,
      avatarUrl: entity.avatarUrl,
      age: entity.age,
      sex: entity.gender?.name,
      heightCm: entity.heightCm,
      weightKg: entity.weightKg,
      goalType: entity.goalType.name,
      activityLevel: entity.activityLevel.name,
      dietType: entity.dietType.name,
      allergies: entity.allergies,
      onboardingCompleted: entity.onboardingCompleted,
      timezone: entity.timezone,
      createdAt: entity.createdAt,
    );
  }

  // ---------------------------------------------------------------------------
  // Enum helpers
  // ---------------------------------------------------------------------------

  static Gender? _parseGender(String? value) {
    if (value == null) return null;
    return Gender.values.cast<Gender?>().firstWhere(
          (e) => e!.name == value,
          orElse: () => null,
        );
  }

  static GoalType _parseGoalType(String? value) {
    if (value == null) return GoalType.generalHealth;
    return GoalType.values.cast<GoalType?>().firstWhere(
              (e) => e!.name == value,
              orElse: () => null,
            ) ??
        GoalType.generalHealth;
  }

  static ActivityLevel _parseActivityLevel(String? value) {
    if (value == null) return ActivityLevel.moderatelyActive;
    return ActivityLevel.values.cast<ActivityLevel?>().firstWhere(
              (e) => e!.name == value,
              orElse: () => null,
            ) ??
        ActivityLevel.moderatelyActive;
  }

  static DietaryPreference _parseDietaryPreference(String? value) {
    if (value == null) return DietaryPreference.standard;
    return DietaryPreference.values.cast<DietaryPreference?>().firstWhere(
              (e) => e!.name == value,
              orElse: () => null,
            ) ??
        DietaryPreference.standard;
  }
}
