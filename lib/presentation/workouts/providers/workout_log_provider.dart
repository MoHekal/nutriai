import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/workout.dart';

class WorkoutLogState {
  final List<Workout> workouts;
  final bool isLoading;
  final String? error;

  const WorkoutLogState({
    this.workouts = const [],
    this.isLoading = false,
    this.error,
  });

  WorkoutLogState copyWith({
    List<Workout>? workouts,
    bool? isLoading,
    String? error,
  }) {
    return WorkoutLogState(
      workouts: workouts ?? this.workouts,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class WorkoutLogNotifier extends StateNotifier<WorkoutLogState> {
  WorkoutLogNotifier() : super(WorkoutLogState(workouts: _mockWorkouts));

  static final List<Workout> _mockWorkouts = [
    Workout(
      id: 'wo-1',
      userId: 'mock-user',
      type: WorkoutType.strength,
      startedAt: DateTime.now().copyWith(hour: 7, minute: 0),
      durationMinutes: 45,
      intensity: WorkoutIntensity.high,
      caloriesBurned: 280,
      muscleGroups: ['Chest', 'Triceps', 'Shoulders'],
      notes: 'Push day - felt strong',
    ),
    Workout(
      id: 'wo-2',
      userId: 'mock-user',
      type: WorkoutType.running,
      startedAt: DateTime.now()
          .subtract(const Duration(days: 1))
          .copyWith(hour: 18, minute: 30),
      durationMinutes: 30,
      intensity: WorkoutIntensity.moderate,
      caloriesBurned: 310,
      muscleGroups: ['Legs', 'Cardio'],
      notes: '5K easy run',
    ),
    Workout(
      id: 'wo-3',
      userId: 'mock-user',
      type: WorkoutType.strength,
      startedAt: DateTime.now()
          .subtract(const Duration(days: 2))
          .copyWith(hour: 7, minute: 15),
      durationMinutes: 55,
      intensity: WorkoutIntensity.high,
      caloriesBurned: 340,
      muscleGroups: ['Back', 'Biceps'],
      notes: 'Pull day',
    ),
    Workout(
      id: 'wo-4',
      userId: 'mock-user',
      type: WorkoutType.yoga,
      startedAt: DateTime.now()
          .subtract(const Duration(days: 3))
          .copyWith(hour: 6, minute: 30),
      durationMinutes: 40,
      intensity: WorkoutIntensity.low,
      caloriesBurned: 120,
      muscleGroups: ['Full Body', 'Flexibility'],
      notes: 'Morning yoga flow',
    ),
  ];

  void addWorkout(Workout workout) {
    state = state.copyWith(workouts: [workout, ...state.workouts]);
  }

  void removeWorkout(String workoutId) {
    state = state.copyWith(
      workouts: state.workouts.where((w) => w.id != workoutId).toList(),
    );
  }
}

final workoutLogProvider =
    StateNotifierProvider<WorkoutLogNotifier, WorkoutLogState>((ref) {
  return WorkoutLogNotifier();
});
