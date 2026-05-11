import '../../domain/entities/workout.dart';
import '../../domain/repositories/workout_repository.dart';
import '../datasources/remote/workout_remote_source.dart';
import '../models/workout_model.dart';

/// Concrete implementation of [WorkoutRepository] backed by Supabase.
class WorkoutRepositoryImpl implements WorkoutRepository {
  final WorkoutRemoteSource _workoutRemoteSource;

  WorkoutRepositoryImpl({required WorkoutRemoteSource workoutRemoteSource})
      : _workoutRemoteSource = workoutRemoteSource;

  @override
  Future<Workout> logWorkout(Workout workout) async {
    try {
      final model = WorkoutModel.fromEntity(workout);
      final result = await _workoutRemoteSource.insertWorkout(model);
      return result.toEntity();
    } catch (e) {
      throw Exception('Failed to log workout: $e');
    }
  }

  @override
  Future<List<Workout>> getWorkoutsForDay(
    String userId,
    DateTime date,
  ) async {
    try {
      final models =
          await _workoutRemoteSource.getWorkoutsForDay(userId, date);
      return models.map((m) => m.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to fetch workouts for day: $e');
    }
  }

  @override
  Future<List<Workout>> getWorkoutsForRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    try {
      final models =
          await _workoutRemoteSource.getWorkoutsForRange(userId, start, end);
      return models.map((m) => m.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to fetch workouts for range: $e');
    }
  }

  @override
  Future<Workout> updateWorkout(Workout workout) async {
    try {
      final model = WorkoutModel.fromEntity(workout);
      final result = await _workoutRemoteSource.updateWorkout(model);
      return result.toEntity();
    } catch (e) {
      throw Exception('Failed to update workout: $e');
    }
  }

  @override
  Future<void> deleteWorkout(String workoutId) async {
    try {
      await _workoutRemoteSource.deleteWorkout(workoutId);
    } catch (e) {
      throw Exception('Failed to delete workout: $e');
    }
  }
}
