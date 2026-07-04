import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../../domain/repositories/profile_repository.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository _repository;
  final ImagePicker _picker = ImagePicker();

  ProfileBloc(this._repository) : super(ProfileInitial()) {
    on<LoadProfile>(_onLoadProfile);
    on<UpdateProfileDetails>(_onUpdateProfileDetails);
    on<PickAndUploadAvatar>(_onPickAndUploadAvatar);
  }

  // ── Task 22: Load real profile from Supabase ───────────────────────────────
  Future<void> _onLoadProfile(
    LoadProfile event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    try {
      final profile = await _repository.fetchProfile(userId: event.userId);
      emit(ProfileLoaded(
        userId: profile.id,
        fullName: profile.fullName,
        email: profile.email,
        statusMsg: profile.statusMsg,
        avatarUrl: profile.avatarUrl,
      ));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  // ── Task 21: Persist profile changes to public.users ──────────────────────
  Future<void> _onUpdateProfileDetails(
    UpdateProfileDetails event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state;
    if (current is! ProfileLoaded) return;

    emit(ProfileLoading());
    try {
      final updated = await _repository.updateProfile(
        userId: current.userId,
        fullName: event.fullName,
        statusMsg: event.statusMsg,
      );
      emit(ProfileUpdateSuccess(
        userId: updated.id,
        fullName: updated.fullName,
        email: updated.email,
        statusMsg: updated.statusMsg,
        avatarUrl: updated.avatarUrl,
      ));
      // Settle back to loaded
      emit(ProfileLoaded(
        userId: updated.id,
        fullName: updated.fullName,
        email: updated.email,
        statusMsg: updated.statusMsg,
        avatarUrl: updated.avatarUrl,
      ));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  // ── Task 19 & 20: Pick image → upload to Storage → update avatar_url ──────
  //
  // Flow:
  //  1. ImagePicker opens the gallery (no camera permission popup on first open)
  //  2. User picks image → we get a File path
  //  3. Emit ProfileAvatarUploading (shows spinner on avatar in UI)
  //  4. Upload bytes to Supabase Storage bucket 'avatars'
  //  5. Storage returns public CDN URL
  //  6. We UPDATE public.users.avatar_url with that URL
  //  7. Emit ProfileLoaded with new avatarUrl → Image.network refreshes
  Future<void> _onPickAndUploadAvatar(
    PickAndUploadAvatar event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state;
    if (current is! ProfileLoaded) return;

    try {
      // Task 19: pick from gallery
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,    // compress to reduce upload size
        maxWidth: 512,       // cap dimensions — avatar doesn't need full res
        maxHeight: 512,
      );

      if (picked == null) return; // user cancelled

      // Show upload spinner on avatar
      emit(ProfileAvatarUploading(
        userId: current.userId,
        fullName: current.fullName,
        email: current.email,
        statusMsg: current.statusMsg,
        avatarUrl: current.avatarUrl,
      ));

      // Task 20: upload to Supabase Storage
      final newAvatarUrl = await _repository.uploadAvatar(
        userId: current.userId,
        imageFile: File(picked.path),
      );

      emit(ProfileLoaded(
        userId: current.userId,
        fullName: current.fullName,
        email: current.email,
        statusMsg: current.statusMsg,
        avatarUrl: newAvatarUrl,
      ));
    } catch (e) {
      // Revert to previous loaded state on error
      emit(ProfileLoaded(
        userId: current.userId,
        fullName: current.fullName,
        email: current.email,
        statusMsg: current.statusMsg,
        avatarUrl: current.avatarUrl,
      ));
    }
  }
}
