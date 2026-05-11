import '../entities/user.dart';

abstract class AuthRepository {
  Future<User?> getCurrentUser();

  Future<User> signUp({
    required String email,
    required String password,
    String? fullName,
  });

  Future<User> signIn({
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<void> resetPassword(String email);

  Stream<User?> authStateChanges();
}
