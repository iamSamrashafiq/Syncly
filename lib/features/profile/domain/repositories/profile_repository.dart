import 'dart:io';
import '../entities/profile_entity.dart';

abstract class ProfileRepository {
  /// Fetch the current user's profile from public.users
  Future<ProfileEntity> fetchProfile({required String userId});

  /// Update full_name and status_msg in public.users
  Future<ProfileEntity> updateProfile({
    required String userId,
    required String fullName,
    required String statusMsg,
  });

  /// Upload avatar to Supabase Storage and update avatar_url in public.users.
  /// Returns the public URL of the uploaded image.
  Future<String> uploadAvatar({
    required String userId,
    required File imageFile,
  });
}
