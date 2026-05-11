import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/meal_item_model.dart';
import '../../models/meal_model.dart';
import 'supabase_client.dart';

/// Remote data source for meal CRUD operations on the Supabase `meals` and
/// `meal_items` tables.
class MealRemoteSource {
  final SupabaseClient _client;

  MealRemoteSource({SupabaseClient? client})
      : _client = client ?? supabaseClient;

  // ---------------------------------------------------------------------------
  // Queries
  // ---------------------------------------------------------------------------

  /// Inserts a meal (and its items) into the database and returns the stored
  /// model with nested items.
  Future<MealModel> insertMeal(MealModel meal) async {
    // Insert the meal row itself.
    final mealJson = meal.toJson();
    await _client.from('meals').insert(mealJson);

    // Insert associated meal items if present.
    if (meal.items != null && meal.items!.isNotEmpty) {
      final itemRows = meal.items!.map((e) => e.toJson()).toList();
      await _client.from('meal_items').insert(itemRows);
    }

    // Fetch back with items included.
    return getMealById(meal.id);
  }

  /// Fetches all meals for a given user on a specific calendar day (UTC).
  Future<List<MealModel>> getMealsForDay(
    String userId,
    DateTime date,
  ) async {
    final dayStart = DateTime.utc(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));

    final rows = await _client
        .from('meals')
        .select('*, meal_items(*)')
        .eq('user_id', userId)
        .gte('logged_at', dayStart.toIso8601String())
        .lt('logged_at', dayEnd.toIso8601String())
        .order('logged_at');

    return (rows as List<dynamic>)
        .map((e) => MealModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Fetches a single meal by its ID, including nested meal items.
  Future<MealModel> getMealById(String mealId) async {
    final row = await _client
        .from('meals')
        .select('*, meal_items(*)')
        .eq('id', mealId)
        .single();

    return MealModel.fromJson(row);
  }

  /// Updates a meal row (and optionally its items).
  Future<MealModel> updateMeal(MealModel meal) async {
    final mealJson = meal.toJson();
    await _client.from('meals').update(mealJson).eq('id', meal.id);

    // Replace meal items: delete existing and re-insert.
    if (meal.items != null) {
      await _client.from('meal_items').delete().eq('meal_id', meal.id);
      if (meal.items!.isNotEmpty) {
        final itemRows = meal.items!.map((e) => e.toJson()).toList();
        await _client.from('meal_items').insert(itemRows);
      }
    }

    return getMealById(meal.id);
  }

  /// Deletes a meal and its items from the database.
  Future<void> deleteMeal(String mealId) async {
    // Items are typically cascade-deleted by a FK constraint, but we
    // explicitly delete them for safety.
    await _client.from('meal_items').delete().eq('meal_id', mealId);
    await _client.from('meals').delete().eq('id', mealId);
  }

  /// Fetches "saved" or favorited meals for a user (meals linked to a recipe).
  Future<List<MealModel>> getSavedMeals(String userId) async {
    final rows = await _client
        .from('meals')
        .select('*, meal_items(*)')
        .eq('user_id', userId)
        .not('recipe_id', 'is', null)
        .order('logged_at', ascending: false);

    return (rows as List<dynamic>)
        .map((e) => MealModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Inserts a single meal item row.
  Future<MealItemModel> insertMealItem(MealItemModel item) async {
    final row = await _client
        .from('meal_items')
        .insert(item.toJson())
        .select()
        .single();
    return MealItemModel.fromJson(row);
  }
}
