import 'package:equatable/equatable.dart';

enum Gender { male, female, other, preferNotToSay }

enum ActivityLevel {
  sedentary,
  lightlyActive,
  moderatelyActive,
  veryActive,
  extremelyActive,
}

enum DietaryPreference {
  standard,
  vegetarian,
  vegan,
  keto,
  paleo,
  mediterranean,
  halal,
  kosher,
  glutenFree,
  other,
}

enum GoalType {
  loseWeight,
  gainMuscle,
  maintain,
  recomp,
  generalHealth,
}

class User extends Equatable {
  final String id;
  final String email;
  final String displayName;
  final String? avatarUrl;
  final int? age;
  final Gender? gender;
  final double? heightCm;
  final double? weightKg;
  final GoalType goalType;
  final ActivityLevel activityLevel;
  final DietaryPreference dietType;
  final List<String> allergies;
  final bool onboardingCompleted;
  final String timezone;
  final DateTime createdAt;

  const User({
    required this.id,
    required this.email,
    required this.displayName,
    this.avatarUrl,
    this.age,
    this.gender,
    this.heightCm,
    this.weightKg,
    this.goalType = GoalType.generalHealth,
    this.activityLevel = ActivityLevel.moderatelyActive,
    this.dietType = DietaryPreference.standard,
    this.allergies = const [],
    this.onboardingCompleted = false,
    required this.timezone,
    required this.createdAt,
  });

  /// Whether the user has provided enough biometric data to calculate targets.
  bool get hasCompleteBiometrics =>
      age != null &&
      gender != null &&
      heightCm != null &&
      weightKg != null;

  /// Body Mass Index, or null if height/weight are not set.
  double? get bmi {
    if (heightCm == null || weightKg == null || heightCm == 0) return null;
    final heightM = heightCm! / 100;
    return weightKg! / (heightM * heightM);
  }

  User copyWith({
    String? id,
    String? email,
    String? displayName,
    String? avatarUrl,
    int? age,
    Gender? gender,
    double? heightCm,
    double? weightKg,
    GoalType? goalType,
    ActivityLevel? activityLevel,
    DietaryPreference? dietType,
    List<String>? allergies,
    bool? onboardingCompleted,
    String? timezone,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      goalType: goalType ?? this.goalType,
      activityLevel: activityLevel ?? this.activityLevel,
      dietType: dietType ?? this.dietType,
      allergies: allergies ?? this.allergies,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      timezone: timezone ?? this.timezone,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        displayName,
        avatarUrl,
        age,
        gender,
        heightCm,
        weightKg,
        goalType,
        activityLevel,
        dietType,
        allergies,
        onboardingCompleted,
        timezone,
        createdAt,
      ];
}
