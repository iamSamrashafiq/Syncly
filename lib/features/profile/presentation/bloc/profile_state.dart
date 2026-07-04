part of 'profile_bloc.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();
  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final String userId;
  final String fullName;
  final String email;
  final String statusMsg;
  final String? avatarUrl;

  const ProfileLoaded({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.statusMsg,
    this.avatarUrl,
  });

  @override
  List<Object?> get props => [userId, fullName, email, statusMsg, avatarUrl];
}

/// Emitted while avatar is being uploaded (shows upload spinner on avatar).
class ProfileAvatarUploading extends ProfileLoaded {
  const ProfileAvatarUploading({
    required super.userId,
    required super.fullName,
    required super.email,
    required super.statusMsg,
    super.avatarUrl,
  });
}

class ProfileUpdateSuccess extends ProfileLoaded {
  const ProfileUpdateSuccess({
    required super.userId,
    required super.fullName,
    required super.email,
    required super.statusMsg,
    super.avatarUrl,
  });
}

class ProfileError extends ProfileState {
  final String message;
  const ProfileError(this.message);
  @override
  List<Object?> get props => [message];
}
