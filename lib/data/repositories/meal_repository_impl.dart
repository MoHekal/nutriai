import 'dart:typed_data';

import '../../domain/entities/meal.dart';
import '../../domain/repositories/meal_repository.dart';
import '../datasources/remote/meal_remote_source.dart';
import '../datasources/remote/storage_remote_source.dart';
import '../models/meal_model.dart';

/// Concrete implementation of [MealRepository] backed by Supabase.
class MealRepositoryImpl implements MealRepository {
  final MealRemoteSource _mealRemoteSource;
  final StorageRemoteSource _storageRemoteSource;

  MealRepositoryImpl({
    required MealRemoteSource mealRemoteSource,
    required StorageRemoteSource storageRemoteSource,
  })  : _mealRemoteSource = mealRemoteSource,
        _storageRemoteSource = storageRemoteSource;

  @override
  Future<Meal> logMeal(Meal meal) async {
    try {
      final model = MealModel.fromEntity(meal);
      final result = await _mealRemoteSource.insertMeal(model);
      return result.toEntity();
    } catch (e) {
      throw Exception('Failed to log meal: $e');
    }
  }

  @override
  Future<List<Meal>> getMealsForDay(String userId, DateTime date) async {
    try {
      final models = await _mealRemoteSource.getMealsForDay(userId, date);
      return models.map((m) => m.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to fetch meals for day: $e');
    }
  }

  @override
  Future<Meal> getMealById(String mealId) async {
    try {
      final model = await _mealRemoteSource.getMealById(mealId);
      return model.toEntity();
    } catch (e) {
      throw Exception('Failed to fetch meal: $e');
    }
  }

  @override
  Future<Meal> updateMeal(Meal meal) async {
    try {
      final model = MealModel.fromEntity(meal);
      final result = await _mealRemoteSource.updateMeal(model);
      return result.toEntity();
    } catch (e) {
      throw Exception('Failed to update meal: $e');
    }
  }

  @override
  Future<void> deleteMeal(String mealId) async {
    try {
      await _mealRemoteSource.deleteMeal(mealId);
    } catch (e) {
      throw Exception('Failed to delete meal: $e');
    }
  }

  @override
  Future<String> uploadMealPhoto(
    String userId,
    String mealId,
    dynamic imageFile,
  ) async {
    try {
      Uint8List bytes;
      if (imageFile is Uint8List) {
        bytes = imageFile;
      } else {
        throw ArgumentError(
            'imageFile must be Uint8List. Received ${imageFile.runtimeType}');
      }

      final url = await _storageRemoteSource.uploadMealPhoto(
        userId: userId,
        mealId: mealId,
        fileBytes: bytes,
      );
      return url;
    } catch (e) {
      throw Exception('Failed to upload meal photo: $e');
    }
  }

  @override
  Future<List<Meal>> getSavedMeals(String userId) async {
    try {
      final models = await _mealRemoteSource.getSavedMeals(userId);
      return models.map((m) => m.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to fetch saved meals: $e');
    }
  }
}
