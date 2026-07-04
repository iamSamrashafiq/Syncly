import '../entities/user_entity.dart';

abstract class AuthRepository {
  /// Returns the currently signed-in user, or null if no session.
  Future<AuthUser?> getCurrentUser();

  /// Sign in with email + password. Throws [AuthException] on failure.
  Future<AuthUser> signIn({required String email, required String password});

  /// Sign up, then auto-creates a row in public.users and user_presence.
  Future<AuthUser> signUp({required String email, required String password});

  /// Signs out and clears the session.
  Future<void> signOut();
}
