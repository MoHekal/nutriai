import '../entities/workout.dart';

abstract class WorkoutRepository {
  Future<Workout> logWorkout(Workout workout);

  Future<List<Workout>> getWorkoutsForDay(String userId, DateTime date);

  Future<List<Workout>> getWorkoutsForRange(
    String userId,
    DateTime start,
    DateTime end,
  );

  Future<Workout> updateWorkout(Workout workout);

  Future<void> deleteWorkout(String workoutId);
}
