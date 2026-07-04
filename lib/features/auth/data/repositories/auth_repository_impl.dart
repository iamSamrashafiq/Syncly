import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _dataSource;

  AuthRepositoryImpl(this._dataSource);

  @override
  Future<AuthUser?> getCurrentUser() => _dataSource.getCurrentUser();

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) => _dataSource.signIn(email: email, password: password);

  @override
  Future<AuthUser> signUp({
    required String email,
    required String password,
  }) => _dataSource.signUp(email: email, password: password);

  @override
  Future<void> signOut() => _dataSource.signOut();
}
