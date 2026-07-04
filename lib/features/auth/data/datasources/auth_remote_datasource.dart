import 'package:supabase_flutter/supabase_flutter.dart'
    hide AuthException, AuthState;

import '../../../../core/constants/supabase_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel?> getCurrentUser();
  Future<UserModel> signIn({required String email, required String password});
  Future<UserModel> signUp({required String email, required String password});
  Future<void> signOut();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient _client;

  AuthRemoteDataSourceImpl(this._client);

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final session = _client.auth.currentSession;
      if (session == null) return null;

      final userId = session.user.id;
      final response = await _client
          .from(SupabaseConstants.usersTable)
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (response == null) return null;
      return UserModel.fromJson(response);
    } catch (e) {
      throw SynclyAuthException('Failed to get current user: $e');
    }
  }

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      print("${response.user}");
      print("${response.session}");
      final user = response.user;

      // if (user == null) {
      //   throw const SynclyAuthException('Sign in failed. Please try again.');
      // }

      // Fetch profile from public.users
      final profile = await _client
          .from(SupabaseConstants.usersTable)
          .select()
          .eq('id', user?.id??"")
          .maybeSingle();

      if (profile == null) {
        return await _createUserProfile(user?.id??"", email.trim());
      }

      return UserModel.fromJson(profile);
    } on SynclyAuthException {
      rethrow;
    } catch (e) {
      // Supabase auth errors have a descriptive .message
      final msg = _extractErrorMessage(e);
      throw SynclyAuthException(msg);
    }
  }

  @override
  Future<UserModel> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
      );
      print("${response.user}");
      print("${response.session}");

      final user = response.user;

      // Create profile row in public.users
      final userModel = await _createUserProfile(user?.id??"", email.trim());

      // Create presence row
      await _client.from(SupabaseConstants.userPresenceTable).upsert({
        'user_id': user?.id??"",
        'is_online': true,
        'last_seen': DateTime.now().toIso8601String(),
      });

      return userModel;
    } on SynclyAuthException {
      rethrow;
    } catch (e) {
      final msg = _extractErrorMessage(e);
      throw SynclyAuthException(msg);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      final userId = _client.auth.currentUser?.id;

      // Mark offline before signing out
      if (userId != null) {
        await _client.from(SupabaseConstants.userPresenceTable).upsert({
          'user_id': userId,
          'is_online': false,
          'last_seen': DateTime.now().toIso8601String(),
        });
      }

      await _client.auth.signOut();
    } catch (e) {
      throw SynclyAuthException('Sign out error: $e');
    }
  }

  // ─── Helpers ───────────────────────────────────────────────────────────────

  Future<UserModel> _createUserProfile(String userId, String email) async {
    final defaultName = email.split('@').first;
    final data = {
      'id': userId,
      'email': email,
      'full_name': defaultName,
      'status_msg': 'Hey, I am using Syncly.',
    };

    await _client.from(SupabaseConstants.usersTable).upsert(data);

    return UserModel(
      id: userId,
      email: email,
      fullName: defaultName,
    );
  }

  String _extractErrorMessage(Object e) {
    // GoTrue / Supabase errors expose a message property via toString
    final str = e.toString();
    if (str.contains('Invalid login credentials')) {
      return 'Incorrect email or password.';
    }
    if (str.contains('User already registered')) {
      return 'An account with this email already exists.';
    }
    if (str.contains('Password should be at least')) {
      return 'Password must be at least 6 characters.';
    }
    if (str.contains('Unable to validate email address')) {
      return 'Please enter a valid email address.';
    }
    return 'Something went wrong. Please try again.';
  }
}
