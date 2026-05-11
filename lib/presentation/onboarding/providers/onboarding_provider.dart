import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../domain/entities/user.dart';

class OnboardingData {
  final String name;
  final int? age;
  final Gender? gender;
  final double? heightCm;
  final double? weightKg;
  final GoalType goalType;
  final DietaryPreference dietType;
  final List<String> allergies;
  final int currentPage;
  final bool isSubmitting;
  final String? error;

  const OnboardingData({
    this.name = '',
    this.age,
    this.gender,
    this.heightCm,
    this.weightKg,
    this.goalType = GoalType.generalHealth,
    this.dietType = DietaryPreference.standard,
    this.allergies = const [],
    this.currentPage = 0,
    this.isSubmitting = false,
    this.error,
  });

  OnboardingData copyWith({
    String? name,
    int? age,
    Gender? gender,
    double? heightCm,
    double? weightKg,
    GoalType? goalType,
    DietaryPreference? dietType,
    List<String>? allergies,
    int? currentPage,
    bool? isSubmitting,
    String? error,
  }) {
    return OnboardingData(
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      goalType: goalType ?? this.goalType,
      dietType: dietType ?? this.dietType,
      allergies: allergies ?? this.allergies,
      currentPage: currentPage ?? this.currentPage,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error,
    );
  }
}

class OnboardingNotifier extends StateNotifier<OnboardingData> {
  OnboardingNotifier() : super(const OnboardingData());

  static const int totalPages = 5;

  void setName(String name) {
    state = state.copyWith(name: name);
  }

  void setAge(int age) {
    state = state.copyWith(age: age);
  }

  void setGender(Gender gender) {
    state = state.copyWith(gender: gender);
  }

  void setHeight(double heightCm) {
    state = state.copyWith(heightCm: heightCm);
  }

  void setWeight(double weightKg) {
    state = state.copyWith(weightKg: weightKg);
  }

  void setGoalType(GoalType goalType) {
    state = state.copyWith(goalType: goalType);
  }

  void setDietType(DietaryPreference dietType) {
    state = state.copyWith(dietType: dietType);
  }

  void toggleAllergy(String allergy) {
    final current = List<String>.from(state.allergies);
    if (current.contains(allergy)) {
      current.remove(allergy);
    } else {
      current.add(allergy);
    }
    state = state.copyWith(allergies: current);
  }

  void addCustomAllergy(String allergy) {
    if (allergy.trim().isEmpty) return;
    final current = List<String>.from(state.allergies);
    if (!current.contains(allergy.trim())) {
      current.add(allergy.trim());
    }
    state = state.copyWith(allergies: current);
  }

  void setPage(int page) {
    state = state.copyWith(currentPage: page);
  }

  void nextPage() {
    if (state.currentPage < totalPages - 1) {
      state = state.copyWith(currentPage: state.currentPage + 1);
    }
  }

  void previousPage() {
    if (state.currentPage > 0) {
      state = state.copyWith(currentPage: state.currentPage - 1);
    }
  }

  Future<bool> submitOnboarding() async {
    state = state.copyWith(isSubmitting: true, error: null);
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        state = state.copyWith(
          isSubmitting: false,
          error: 'Not authenticated',
        );
        return false;
      }

      await Supabase.instance.client.from('profiles').upsert({
        'id': userId,
        'display_name': state.name,
        'age': state.age,
        'gender': state.gender?.name,
        'height_cm': state.heightCm,
        'weight_kg': state.weightKg,
        'goal_type': state.goalType.name,
        'diet_type': state.dietType.name,
        'allergies': state.allergies,
        'onboarding_completed': true,
        'updated_at': DateTime.now().toIso8601String(),
      });

      state = state.copyWith(isSubmitting: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Failed to save profile. Please try again.',
      );
      return false;
    }
  }
}

final onboardingProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingData>((ref) {
  return OnboardingNotifier();
});
