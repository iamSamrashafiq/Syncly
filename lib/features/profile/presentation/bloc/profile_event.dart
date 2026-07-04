part of 'profile_bloc.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object?> get props => [];
}

/// Loads profile from Supabase for [userId].
class LoadProfile extends ProfileEvent {
  final String userId;
  const LoadProfile(this.userId);
  @override
  List<Object?> get props => [userId];
}

/// Updates full_name and status_msg in public.users.
class UpdateProfileDetails extends ProfileEvent {
  final String fullName;
  final String statusMsg;

  const UpdateProfileDetails({
    required this.fullName,
    required this.statusMsg,
  });

  @override
  List<Object?> get props => [fullName, statusMsg];
}

/// Task 20 — picks an image from gallery and uploads to Supabase Storage.
class PickAndUploadAvatar extends ProfileEvent {
  const PickAndUploadAvatar();
}
