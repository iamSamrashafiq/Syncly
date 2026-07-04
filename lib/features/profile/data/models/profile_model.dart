import '../../domain/entities/profile_entity.dart';

class ProfileModel extends ProfileEntity {
  const ProfileModel({
    required super.id,
    required super.email,
    required super.fullName,
    super.avatarUrl,
    super.statusMsg,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String,
      email: json['email'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      statusMsg: json['status_msg'] as String? ?? 'Hey, I am using Syncly.',
    );
  }

  Map<String, dynamic> toUpdateJson() => {
        'full_name': fullName,
        'status_msg': statusMsg,
      };

  ProfileEntity toEntity() => ProfileEntity(
        id: id,
        email: email,
        fullName: fullName,
        avatarUrl: avatarUrl,
        statusMsg: statusMsg,
      );
}
