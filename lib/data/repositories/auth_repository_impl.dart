import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/remote/auth_remote_source.dart';

/// Concrete implementation of [AuthRepository] backed by Supabase Auth.
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteSource _authRemoteSource;

  AuthRepositoryImpl({required AuthRemoteSource authRemoteSource})
      : _authRemoteSource = authRemoteSource;

  @override
  Future<User?> getCurrentUser() async {
    try {
      final model = await _authRemoteSource.getCurrentUser();
      return model?.toEntity();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<User> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    try {
      final model = await _authRemoteSource.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );
      return model.toEntity();
    } catch (e) {
      throw Exception('Sign-up failed: $e');
    }
  }

  @override
  Future<User> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final model = await _authRemoteSource.signIn(
        email: email,
        password: password,
      );
      return model.toEntity();
    } catch (e) {
      throw Exception('Sign-in failed: $e');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _authRemoteSource.signOut();
    } catch (e) {
      throw Exception('Sign-out failed: $e');
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await _authRemoteSource.resetPassword(email);
    } catch (e) {
      throw Exception('Password reset failed: $e');
    }
  }

  @override
  Stream<User?> authStateChanges() {
    return _authRemoteSource.authStateChanges().map(
          (model) => model?.toEntity(),
        );
  }
}
