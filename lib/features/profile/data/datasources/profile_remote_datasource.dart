import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/supabase_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../models/profile_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// SUPABASE STORAGE — HOW IT WORKS
//
// Supabase Storage is an S3-compatible file store with buckets.
// We use the 'avatars' bucket (public read, authenticated write).
//
// Upload flow:
//   1. client.storage.from('avatars').uploadBinary(path, bytes)
//      → uploads file bytes to the bucket at the given path
//   2. client.storage.from('avatars').getPublicUrl(path)
//      → returns the CDN public URL
//   3. UPDATE public.users SET avatar_url = publicUrl
//      → saves the URL to the user's profile row
//
// Path strategy: 'userId/avatar.jpg'
//   - One avatar per user — uploading overwrites the previous one (upsert: true)
// ─────────────────────────────────────────────────────────────────────────────

abstract class ProfileRemoteDataSource {
  Future<ProfileModel> fetchProfile({required String userId});
  Future<ProfileModel> updateProfile({
    required String userId,
    required String fullName,
    required String statusMsg,
  });
  Future<String> uploadAvatar({
    required String userId,
    required File imageFile,
  });
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final SupabaseClient _client;

  ProfileRemoteDataSourceImpl(this._client);

  // ── Task 22: Fetch profile from public.users ───────────────────────────────
  @override
  Future<ProfileModel> fetchProfile({required String userId}) async {
    try {
      final response = await _client
          .from(SupabaseConstants.usersTable)
          .select()
          .eq('id', userId)
          .single();
      return ProfileModel.fromJson(response);
    } catch (e) {
      throw ServerException('Failed to load profile: $e');
    }
  }

  // ── Task 21: Update full_name + status_msg ────────────────────────────────
  @override
  Future<ProfileModel> updateProfile({
    required String userId,
    required String fullName,
    required String statusMsg,
  }) async {
    try {
      final response = await _client
          .from(SupabaseConstants.usersTable)
          .update({
            'full_name': fullName,
            'status_msg': statusMsg,
          })
          .eq('id', userId)
          .select()
          .single();
      return ProfileModel.fromJson(response);
    } catch (e) {
      throw ServerException('Failed to update profile: $e');
    }
  }

  // ── Task 20: Upload avatar to Supabase Storage ────────────────────────────
  @override
  Future<String> uploadAvatar({
    required String userId,
    required File imageFile,
  }) async {
    try {
      final storagePath = '$userId/avatar.jpg';
      final bytes = await imageFile.readAsBytes();

      // upsert: true → overwrites existing file without a conflict error
      await _client.storage
          .from(SupabaseConstants.avatarsBucket)
          .uploadBinary(
            storagePath,
            bytes,
            fileOptions: const FileOptions(
              contentType: 'image/jpeg',
              upsert: true,
            ),
          );

      // Get the CDN public URL
      final publicUrl = _client.storage
          .from(SupabaseConstants.avatarsBucket)
          .getPublicUrl(storagePath);

      // Persist clean URL to the user's row in public.users
      await _client
          .from(SupabaseConstants.usersTable)
          .update({'avatar_url': publicUrl})
          .eq('id', userId);

      // Return URL with cache-buster so Image.network reloads immediately
      return '$publicUrl?v=${DateTime.now().millisecondsSinceEpoch}';
    } catch (e) {
      throw ServerException('Failed to upload avatar: $e');
    }
  }
}
