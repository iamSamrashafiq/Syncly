import 'package:equatable/equatable.dart';

class ProfileEntity extends Equatable {
  final String id;
  final String email;
  final String fullName;
  final String? avatarUrl;
  final String statusMsg;

  const ProfileEntity({
    required this.id,
    required this.email,
    required this.fullName,
    this.avatarUrl,
    this.statusMsg = 'Hey, I am using Syncly.',
  });

  ProfileEntity copyWith({
    String? fullName,
    String? avatarUrl,
    String? statusMsg,
  }) {
    return ProfileEntity(
      id: id,
      email: email,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      statusMsg: statusMsg ?? this.statusMsg,
    );
  }

  @override
  List<Object?> get props => [id, email, fullName, avatarUrl, statusMsg];
}
