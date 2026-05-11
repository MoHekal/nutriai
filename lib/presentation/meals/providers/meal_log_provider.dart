import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/meal.dart';
import '../../../domain/entities/meal_item.dart';
import '../../../domain/entities/nutrition_info.dart';

class MealLogState {
  final List<Meal> meals;
  final bool isLoading;
  final String? error;

  const MealLogState({
    this.meals = const [],
    this.isLoading = false,
    this.error,
  });

  MealLogState copyWith({
    List<Meal>? meals,
    bool? isLoading,
    String? error,
  }) {
    return MealLogState(
      meals: meals ?? this.meals,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class MealLogNotifier extends StateNotifier<MealLogState> {
  MealLogNotifier() : super(MealLogState(meals: _mockMeals));

  static final List<Meal> _mockMeals = [
    Meal(
      id: 'meal-1',
      userId: 'mock-user',
      type: MealType.breakfast,
      loggedAt: DateTime.now().copyWith(hour: 8, minute: 15),
      source: MealSource.photo,
      items: const [
        MealItem(
          id: 'item-1',
          mealId: 'meal-1',
          userId: 'mock-user',
          name: 'Scrambled Eggs',
          quantity: 2,
          unit: 'large',
          nutrition: NutritionInfo(
            calories: 182,
            proteinG: 12.6,
            carbsG: 1.6,
            fatG: 13.4,
          ),
        ),
        MealItem(
          id: 'item-2',
          mealId: 'meal-1',
          userId: 'mock-user',
          name: 'Whole Wheat Toast',
          quantity: 2,
          unit: 'slice',
          nutrition: NutritionInfo(
            calories: 160,
            proteinG: 6,
            carbsG: 28,
            fatG: 2.4,
          ),
        ),
        MealItem(
          id: 'item-3',
          mealId: 'meal-1',
          userId: 'mock-user',
          name: 'Black Coffee',
          quantity: 1,
          unit: 'cup',
          nutrition: NutritionInfo(
            calories: 5,
            proteinG: 0.3,
            carbsG: 0,
            fatG: 0,
          ),
        ),
      ],
      totalNutrition: const NutritionInfo(
        calories: 347,
        proteinG: 18.9,
        carbsG: 29.6,
        fatG: 15.8,
      ),
      confidenceScore: 0.92,
    ),
    Meal(
      id: 'meal-2',
      userId: 'mock-user',
      type: MealType.lunch,
      loggedAt: DateTime.now().copyWith(hour: 12, minute: 45),
      source: MealSource.text,
      rawInputText: 'Grilled chicken breast with quinoa and roasted vegetables',
      items: const [
        MealItem(
          id: 'item-4',
          mealId: 'meal-2',
          userId: 'mock-user',
          name: 'Grilled Chicken Breast',
          quantity: 200,
          unit: 'g',
          nutrition: NutritionInfo(
            calories: 330,
            proteinG: 62,
            carbsG: 0,
            fatG: 7.2,
          ),
        ),
        MealItem(
          id: 'item-5',
          mealId: 'meal-2',
          userId: 'mock-user',
          name: 'Quinoa',
          quantity: 150,
          unit: 'g',
          nutrition: NutritionInfo(
            calories: 180,
            proteinG: 6.6,
            carbsG: 32.4,
            fatG: 2.7,
          ),
        ),
        MealItem(
          id: 'item-6',
          mealId: 'meal-2',
          userId: 'mock-user',
          name: 'Roasted Mixed Vegetables',
          quantity: 200,
          unit: 'g',
          nutrition: NutritionInfo(
            calories: 110,
            proteinG: 3.2,
            carbsG: 18.5,
            fatG: 4.1,
          ),
        ),
      ],
      totalNutrition: const NutritionInfo(
        calories: 620,
        proteinG: 71.8,
        carbsG: 50.9,
        fatG: 14.0,
      ),
      confidenceScore: 0.88,
    ),
    Meal(
      id: 'meal-3',
      userId: 'mock-user',
      type: MealType.snack,
      loggedAt: DateTime.now().copyWith(hour: 15, minute: 30),
      source: MealSource.quick,
      items: const [
        MealItem(
          id: 'item-7',
          mealId: 'meal-3',
          userId: 'mock-user',
          name: 'Greek Yogurt',
          quantity: 200,
          unit: 'g',
          nutrition: NutritionInfo(
            calories: 130,
            proteinG: 20,
            carbsG: 6,
            fatG: 3.5,
          ),
        ),
        MealItem(
          id: 'item-8',
          mealId: 'meal-3',
          userId: 'mock-user',
          name: 'Blueberries',
          quantity: 80,
          unit: 'g',
          nutrition: NutritionInfo(
            calories: 46,
            proteinG: 0.6,
            carbsG: 11.6,
            fatG: 0.3,
          ),
        ),
      ],
      totalNutrition: const NutritionInfo(
        calories: 176,
        proteinG: 20.6,
        carbsG: 17.6,
        fatG: 3.8,
      ),
      confidenceScore: 0.95,
    ),
  ];

  void addMeal(Meal meal) {
    state = state.copyWith(meals: [...state.meals, meal]);
  }

  void removeMeal(String mealId) {
    state = state.copyWith(
      meals: state.meals.where((m) => m.id != mealId).toList(),
    );
  }
}

final mealLogProvider =
    StateNotifierProvider<MealLogNotifier, MealLogState>((ref) {
  return MealLogNotifier();
});
