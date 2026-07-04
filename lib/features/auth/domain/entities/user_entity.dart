import 'package:equatable/equatable.dart';

class AuthUser extends Equatable {
  final String id;
  final String email;
  final String fullName;
  final String? avatarUrl;
  final String statusMsg;

  const AuthUser({
    required this.id,
    required this.email,
    this.fullName = '',
    this.avatarUrl,
    this.statusMsg = 'Hey, I am using Syncly.',
  });

  AuthUser copyWith({
    String? id,
    String? email,
    String? fullName,
    String? avatarUrl,
    String? statusMsg,
  }) {
    return AuthUser(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      statusMsg: statusMsg ?? this.statusMsg,
    );
  }

  @override
  List<Object?> get props => [id, email, fullName, avatarUrl, statusMsg];
}
