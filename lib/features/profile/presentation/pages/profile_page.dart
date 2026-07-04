import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/profile_bloc.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _nameController = TextEditingController();
  final _statusController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load profile using the authenticated user's real UUID
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.read<ProfileBloc>().add(LoadProfile(authState.user.id));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  void _onSavePressed() {
    final name = _nameController.text.trim();
    final status = _statusController.text.trim();
    if (name.isNotEmpty) {
      context.read<ProfileBloc>().add(UpdateProfileDetails(
            fullName: name,
            statusMsg: status.isNotEmpty ? status : 'Hey, I am using Syncly.',
          ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration:
          const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: BlocConsumer<ProfileBloc, ProfileState>(
          listener: (context, state) {
            // Populate fields when profile loads
            if (state is ProfileLoaded) {
              _nameController.text = state.fullName;
              _statusController.text = state.statusMsg;
            }
            if (state is ProfileUpdateSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Profile saved!',
                      style: TextStyle(fontFamily: 'Urbanist')),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              );
            }
            if (state is ProfileError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message,
                      style: const TextStyle(fontFamily: 'Urbanist')),
                  backgroundColor: Colors.redAccent,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is ProfileLoading) {
              return const Center(
                child:
                    CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (state is ProfileLoaded) {
              return _buildBody(state);
            }

            if (state is ProfileError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        color: AppColors.grey, size: 40),
                    const SizedBox(height: 12),
                    Text(state.message,
                        style: const TextStyle(
                            fontFamily: 'Urbanist', color: AppColors.grey)),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () {
                        final authState = context.read<AuthBloc>().state;
                        if (authState is Authenticated) {
                          context
                              .read<ProfileBloc>()
                              .add(LoadProfile(authState.user.id));
                        }
                      },
                      child: const Text('Retry',
                          style: TextStyle(color: AppColors.primary)),
                    ),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildBody(ProfileLoaded state) {
    final isUploading = state is ProfileAvatarUploading;

    return SafeArea(
      child: SingleChildScrollView(
        padding:
            const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'My Profile',
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: AppColors.dark,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                state.email,
                style: const TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 13,
                  color: AppColors.grey,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // ── Avatar with upload tap ──────────────────────────────────
            GestureDetector(
              onTap: isUploading
                  ? null
                  : () => context
                      .read<ProfileBloc>()
                      .add(const PickAndUploadAvatar()),
              child: Stack(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: AppColors.white, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.dark.withValues(alpha: 0.08),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(60),
                      child: state.avatarUrl != null
                          ? Image.network(
                              state.avatarUrl!,
                              fit: BoxFit.cover,
                              // key forces rebuild when URL changes
                              key: ValueKey(state.avatarUrl),
                              errorBuilder: (_, _, _) =>
                                  _fallbackAvatar(state.fullName),
                            )
                          : _fallbackAvatar(state.fullName),
                    ),
                  ),
                  // Camera icon or upload spinner
                  Positioned(
                    bottom: 0,
                    right: 4,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.primaryGradient,
                      ),
                      alignment: Alignment.center,
                      child: isUploading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  color: AppColors.white, strokeWidth: 2),
                            )
                          : const Icon(Icons.camera_alt_outlined,
                              color: AppColors.white, size: 16),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap to change photo',
              style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 12,
                  color: AppColors.grey),
            ),
            const SizedBox(height: 32),

            // ── Full name field ─────────────────────────────────────────
            _buildTextField(
              controller: _nameController,
              hintText: 'Full Name',
              icon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 16),

            // ── Status message field ────────────────────────────────────
            _buildTextField(
              controller: _statusController,
              hintText: 'Status message',
              icon: Icons.edit_note_rounded,
            ),
            const SizedBox(height: 32),

            // ── Save button ─────────────────────────────────────────────
            GestureDetector(
              onTap: _onSavePressed,
              child: Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: AppColors.primaryGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Save Changes',
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Logout button ───────────────────────────────────────────
            GestureDetector(
              onTap: () =>
                  context.read<AuthBloc>().add(const LogoutRequested()),
              child: Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  color: AppColors.lightGrey,
                  border: Border.all(
                      color: AppColors.dark.withValues(alpha: 0.03)),
                ),
                alignment: Alignment.center,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout_rounded,
                        color: Colors.redAccent, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Logout',
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _fallbackAvatar(String name) {
    return Container(
      color: AppColors.secondary.withValues(alpha: 0.1),
      alignment: Alignment.center,
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: const TextStyle(
          color: AppColors.secondary,
          fontWeight: FontWeight.w600,
          fontSize: 40,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.02),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(
          color: AppColors.dark,
          fontSize: 15,
          fontWeight: FontWeight.w500,
          fontFamily: 'Urbanist',
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(
            color: AppColors.grey,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            fontFamily: 'Urbanist',
          ),
          prefixIcon: Padding(
            padding:
                const EdgeInsets.only(left: 20.0, right: 12.0),
            child: Icon(icon, color: AppColors.grey, size: 20),
          ),
          prefixIconConstraints: const BoxConstraints(
              minWidth: 40, minHeight: 40),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
              vertical: 18, horizontal: 20),
        ),
      ),
    );
  }
}
