import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/user_model.dart';
import 'supabase_client.dart';

/// Remote data source for authentication operations backed by Supabase Auth.
class AuthRemoteSource {
  final SupabaseClient _client;

  AuthRemoteSource({SupabaseClient? client})
      : _client = client ?? supabaseClient;

  // ---------------------------------------------------------------------------
  // Auth operations
  // ---------------------------------------------------------------------------

  /// Signs up a new user with email / password and optionally stores the
  /// display name in user metadata.
  Future<UserModel> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {
        if (fullName != null) 'full_name': fullName,
      },
    );

    final user = response.user;
    if (user == null) {
      throw Exception('Sign-up succeeded but no user was returned.');
    }

    // Fetch the profile row that the database trigger should have created.
    final profile =
        await _client.from('users').select().eq('id', user.id).single();
    return UserModel.fromJson(profile);
  }

  /// Signs in an existing user with email / password.
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    final user = response.user;
    if (user == null) {
      throw Exception('Sign-in succeeded but no user was returned.');
    }

    final profile =
        await _client.from('users').select().eq('id', user.id).single();
    return UserModel.fromJson(profile);
  }

  /// Signs the current user out.
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Sends a password-reset email.
  Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  /// Returns the currently authenticated Supabase [User], or `null`.
  User? get currentAuthUser => _client.auth.currentUser;

  /// Fetches the profile model for the currently authenticated user, or `null`
  /// if no user is signed in.
  Future<UserModel?> getCurrentUser() async {
    final authUser = _client.auth.currentUser;
    if (authUser == null) return null;

    final profile =
        await _client.from('users').select().eq('id', authUser.id).single();
    return UserModel.fromJson(profile);
  }

  /// Streams auth state changes and maps each event to a [UserModel] (or
  /// `null` on sign-out).
  Stream<UserModel?> authStateChanges() {
    return _client.auth.onAuthStateChange.asyncMap((event) async {
      final session = event.session;
      if (session == null) return null;

      try {
        final profile = await _client
            .from('users')
            .select()
            .eq('id', session.user.id)
            .single();
        return UserModel.fromJson(profile);
      } catch (_) {
        return null;
      }
    });
  }
}
