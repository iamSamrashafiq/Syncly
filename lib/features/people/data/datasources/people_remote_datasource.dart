import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/supabase_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../models/people_user_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// HOW SUPABASE QUERIES WORK
// ─────────────────────────────────────────────────────────────────────────────
//
// Supabase exposes your Postgres tables as a REST-like API.
// In Flutter you use the `supabase_flutter` package which wraps it.
//
// Basic pattern:
//   client.from('table_name')   → target a table
//         .select('col1, col2') → pick columns (like SQL SELECT)
//         .eq('col', value)     → WHERE col = value
//         .neq('col', value)    → WHERE col != value
//         .order('col')         → ORDER BY
//         .limit(n)             → LIMIT n
//         .maybeSingle()        → expect 0 or 1 row (returns Map? or null)
//         .single()             → expect exactly 1 row (throws if 0 or >1)
//         (nothing)             → returns List<Map> (all matching rows)
//
// JOIN syntax — Supabase uses PostgREST resource embedding:
//   .select('*, user_presence(*)')
//   This tells Postgres: "give me all columns from `users`, PLUS
//   nest the matching row from `user_presence` under the key 'user_presence'".
//   It works because we have a foreign key: user_presence.user_id → users.id
// ─────────────────────────────────────────────────────────────────────────────

abstract class PeopleRemoteDataSource {
  Future<List<PeopleUserModel>> fetchUsers({required String currentUserId});
  Stream<List<PeopleUserModel>> watchPresence({required String currentUserId});
}

class PeopleRemoteDataSourceImpl implements PeopleRemoteDataSource {
  final SupabaseClient _client;

  PeopleRemoteDataSourceImpl(this._client);

  // ─── Task 7: Fetch all users (excluding self) with presence joined ──────────
  //
  // SQL equivalent:
  //   SELECT users.*, user_presence.is_online
  //   FROM users
  //   LEFT JOIN user_presence ON user_presence.user_id = users.id
  //   WHERE users.id != currentUserId
  //   ORDER BY full_name ASC
  //
  // In Supabase Flutter:
  //   .select('*, user_presence(*)')  → left join user_presence
  //   .neq('id', currentUserId)       → exclude self
  //   .order('full_name')             → alphabetical sort
  @override
  Future<List<PeopleUserModel>> fetchUsers({
    required String currentUserId,
  }) async {
    try {
      final response = await _client
          .from(SupabaseConstants.usersTable)
          .select('*, user_presence(*)')   // JOIN: embed user_presence row
          .neq('id', currentUserId)        // exclude current user
          .order('full_name');             // alphabetical

      // `response` is List<Map<String,dynamic>> at this point.
      // Each map looks like:
      //   { "id": "...", "full_name": "...", "user_presence": { "is_online": true } }
      return (response as List)
          .map((row) => PeopleUserModel.fromJson(row as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ServerException('Failed to load users: $e');
    }
  }

  // ─── Task 8: Real-time presence via Supabase Realtime ──────────────────────
  //
  // HOW SUPABASE REALTIME WORKS:
  //
  // Supabase Realtime listens to Postgres's Write-Ahead Log (WAL).
  // When any row changes (INSERT / UPDATE / DELETE), Supabase pushes
  // that change over a WebSocket to all subscribed clients.
  //
  // To use it in Flutter:
  //   client.from('table').stream(primaryKey: ['id'])
  //
  // .stream() returns a Dart Stream<List<Map>> — it:
  //   1. Fires immediately with current data (initial load)
  //   2. Fires again every time data changes in that table
  //
  // Here we subscribe to `user_presence` changes.
  // When someone comes online/offline → the stream emits → we re-fetch
  // the full user list (with presence joined) → UI rebuilds.
  //
  // Why re-fetch instead of using the stream diff?
  //   Because .stream() gives us user_presence rows only, but we need
  //   the full PeopleUser (name, avatar, etc.). Re-fetching is simpler
  //   and cheap for a people list of typical size.
  @override
  Stream<List<PeopleUserModel>> watchPresence({
    required String currentUserId,
  }) {
    // .stream() on user_presence: emits List<Map> for every change.
    // We transform each emission into a fresh user fetch.
    return _client
        .from(SupabaseConstants.userPresenceTable)
        .stream(primaryKey: ['user_id'])
        .asyncMap((_) async {
          // Each time presence changes, re-fetch full user list
          return fetchUsers(currentUserId: currentUserId);
        });
  }
}
