import '../../domain/entities/people_user_entity.dart';
import '../../domain/repositories/people_repository.dart';
import '../datasources/people_remote_datasource.dart';

// ─────────────────────────────────────────────────────────────────────────────
// WHY THIS CLASS EXISTS (Repository Pattern)
// ─────────────────────────────────────────────────────────────────────────────
//
// Clean Architecture has 3 layers:
//
//  [Presentation] BLoC  →  [Domain] Repository (abstract)  →  [Data] Impl
//
// The BLoC only knows about the abstract PeopleRepository interface.
// This impl class is the bridge that converts DataSource results
// (PeopleUserModel from Supabase) into domain entities (PeopleUser).
//
// Benefits:
//   • You can swap Supabase for Firebase/mock without touching the BLoC
//   • BLoC code reads clean — no Supabase-specific types leak into it
//   • Easy to unit-test by injecting a mock repository
// ─────────────────────────────────────────────────────────────────────────────

class PeopleRepositoryImpl implements PeopleRepository {
  final PeopleRemoteDataSource _dataSource;

  PeopleRepositoryImpl(this._dataSource);

  @override
  Future<List<PeopleUser>> fetchUsers({required String currentUserId}) async {
    final models = await _dataSource.fetchUsers(currentUserId: currentUserId);
    // Convert List<PeopleUserModel> → List<PeopleUser> (domain entity)
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Stream<List<PeopleUser>> watchPresence({required String currentUserId}) {
    return _dataSource
        .watchPresence(currentUserId: currentUserId)
        .map((models) => models.map((m) => m.toEntity()).toList());
  }
}
