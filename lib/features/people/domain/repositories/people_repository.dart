import '../entities/people_user_entity.dart';

/// Contract that defines WHAT the people feature can do.
/// The BLoC depends only on this interface — never on Supabase directly.
/// This makes the feature testable and swappable (mock ↔ real).
abstract class PeopleRepository {
  /// Fetches all registered users EXCEPT the currently logged-in user,
  /// with their real-time presence status joined in.
  Future<List<PeopleUser>> fetchUsers({required String currentUserId});

  /// Returns a stream that emits the full updated user list
  /// whenever any user's presence (online/offline) changes.
  Stream<List<PeopleUser>> watchPresence({required String currentUserId});
}
