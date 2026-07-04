import '../../domain/entities/user_entity.dart';

/// Data model for mapping Supabase JSON to [AuthUser] entity.
class UserModel extends AuthUser {
  const UserModel({
    required super.id,
    required super.email,
    super.fullName,
    super.avatarUrl,
    super.statusMsg,
  });

  /// From Supabase `users` table row
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      statusMsg: json['status_msg'] as String? ?? 'Hey, I am using Syncly.',
    );
  }

  /// To Supabase `users` table JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'avatar_url': avatarUrl,
      'status_msg': statusMsg,
    };
  }

  /// Convert to domain entity
  AuthUser toEntity() {
    return AuthUser(
      id: id,
      email: email,
      fullName: fullName,
      avatarUrl: avatarUrl,
      statusMsg: statusMsg,
    );
  }
}
