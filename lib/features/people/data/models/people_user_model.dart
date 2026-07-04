import '../../domain/entities/people_user_entity.dart';

/// Maps a Supabase database row → [PeopleUser] domain entity.
///
/// The query this model expects is a JOIN between `users` and
/// `user_presence`, which looks like this in JSON:
/// {
///   "id": "uuid...",
///   "full_name": "John Doe",
///   "avatar_url": "https://...",
///   "status_msg": "Hey there!",
///   "user_presence": {          ← nested object from the join
///     "is_online": true
///   }
/// }
///
/// Supabase returns nested relations as an object when you use
/// `.select('*, user_presence(*)')` — the nested key name matches
/// the table name you joined.
class PeopleUserModel extends PeopleUser {
  const PeopleUserModel({
    required super.id,
    required super.name,
    required super.status,
    super.imageUrl,
    super.isOnline,
  });

  factory PeopleUserModel.fromJson(Map<String, dynamic> json) {
    // The joined user_presence row comes back as a nested Map.
    // If the user has no presence row yet, it will be null.
    final presence = json['user_presence'] as Map<String, dynamic>?;
    final isOnline = presence?['is_online'] as bool? ?? false;

    return PeopleUserModel(
      id: json['id'] as String,
      name: json['full_name'] as String? ?? 'Unknown',
      status: json['status_msg'] as String? ?? 'Hey, I am using Syncly.',
      imageUrl: json['avatar_url'] as String?,
      isOnline: isOnline,
    );
  }

  PeopleUser toEntity() => PeopleUser(
        id: id,
        name: name,
        status: status,
        imageUrl: imageUrl,
        isOnline: isOnline,
      );
}
