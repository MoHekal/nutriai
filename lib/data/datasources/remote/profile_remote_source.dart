import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/goal_model.dart';
import '../../models/user_model.dart';
import 'supabase_client.dart';

/// Remote data source for user profile and goal operations on the Supabase
/// `users` and `goals` tables.
class ProfileRemoteSource {
  final SupabaseClient _client;

  ProfileRemoteSource({SupabaseClient? client})
      : _client = client ?? supabaseClient;

  // ---------------------------------------------------------------------------
  // Profile
  // ---------------------------------------------------------------------------

  /// Fetches a user profile by ID.
  Future<UserModel> getProfile(String userId) async {
    final row =
        await _client.from('users').select().eq('id', userId).single();
    return UserModel.fromJson(row);
  }

  /// Updates a user profile row and returns the updated model.
  Future<UserModel> updateProfile(UserModel user) async {
    final row = await _client
        .from('users')
        .update(user.toJson())
        .eq('id', user.id)
        .select()
        .single();
    return UserModel.fromJson(row);
  }

  /// Marks onboarding as completed for the given user.
  Future<void> completeOnboarding(String userId) async {
    await _client
        .from('users')
        .update({'onboarding_completed': true})
        .eq('id', userId);
  }

  // ---------------------------------------------------------------------------
  // Goals
  // ---------------------------------------------------------------------------

  /// Fetches the currently active goal for a user via an RPC call.
  Future<GoalModel> getActiveGoal(String userId) async {
    final result = await _client.rpc(
      'get_active_goal',
      params: {'p_user_id': userId},
    );

    if (result == null || (result is List && result.isEmpty)) {
      throw Exception('No active goal found for user $userId');
    }

    final data = result is List ? result.first : result;
    return GoalModel.fromJson(data as Map<String, dynamic>);
  }

  /// Creates a new goal, deactivating any previous active goal, using an RPC
  /// call. Returns the newly created goal.
  Future<GoalModel> setNewGoal({
    required String userId,
    required int calorieTarget,
    required int proteinTarget,
    required int carbTarget,
    required int fatTarget,
    int workoutTarget = 3,
  }) async {
    final result = await _client.rpc(
      'set_new_goal',
      params: {
        'p_user_id': userId,
        'p_calorie_target': calorieTarget,
        'p_protein_target': proteinTarget,
        'p_carb_target': carbTarget,
        'p_fat_target': fatTarget,
        'p_workout_target': workoutTarget,
      },
    );

    if (result == null || (result is List && result.isEmpty)) {
      throw Exception('Failed to set new goal for user $userId');
    }

    final data = result is List ? result.first : result;
    return GoalModel.fromJson(data as Map<String, dynamic>);
  }
}
