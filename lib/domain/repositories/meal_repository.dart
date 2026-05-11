import '../entities/meal.dart';

abstract class MealRepository {
  Future<Meal> logMeal(Meal meal);

  Future<List<Meal>> getMealsForDay(String userId, DateTime date);

  Future<Meal> getMealById(String mealId);

  Future<Meal> updateMeal(Meal meal);

  Future<void> deleteMeal(String mealId);

  Future<String> uploadMealPhoto(
    String userId,
    String mealId,
    dynamic imageFile,
  );

  Future<List<Meal>> getSavedMeals(String userId);
}
