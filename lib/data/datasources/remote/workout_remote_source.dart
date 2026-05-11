import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/workout_model.dart';
import 'supabase_client.dart';

/// Remote data source for workout CRUD operations on the Supabase `workouts`
/// table.
class WorkoutRemoteSource {
  final SupabaseClient _client;

  WorkoutRemoteSource({SupabaseClient? client})
      : _client = client ?? supabaseClient;

  // ---------------------------------------------------------------------------
  // Queries
  // ---------------------------------------------------------------------------

  /// Inserts a new workout row and returns the stored model.
  Future<WorkoutModel> insertWorkout(WorkoutModel workout) async {
    final row = await _client
        .from('workouts')
        .insert(workout.toJson())
        .select()
        .single();
    return WorkoutModel.fromJson(row);
  }

  /// Fetches all workouts for a given user on a specific calendar day (UTC).
  Future<List<WorkoutModel>> getWorkoutsForDay(
    String userId,
    DateTime date,
  ) async {
    final dayStart = DateTime.utc(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));

    final rows = await _client
        .from('workouts')
        .select()
        .eq('user_id', userId)
        .gte('started_at', dayStart.toIso8601String())
        .lt('started_at', dayEnd.toIso8601String())
        .order('started_at');

    return (rows as List<dynamic>)
        .map((e) => WorkoutModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Fetches workouts within a date range (inclusive start, exclusive end).
  Future<List<WorkoutModel>> getWorkoutsForRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    final rows = await _client
        .from('workouts')
        .select()
        .eq('user_id', userId)
        .gte('started_at', start.toIso8601String())
        .lt('started_at', end.toIso8601String())
        .order('started_at');

    return (rows as List<dynamic>)
        .map((e) => WorkoutModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Updates an existing workout row.
  Future<WorkoutModel> updateWorkout(WorkoutModel workout) async {
    final row = await _client
        .from('workouts')
        .update(workout.toJson())
        .eq('id', workout.id)
        .select()
        .single();
    return WorkoutModel.fromJson(row);
  }

  /// Deletes a workout by its ID.
  Future<void> deleteWorkout(String workoutId) async {
    await _client.from('workouts').delete().eq('id', workoutId);
  }
}
