import 'dart:io';

import '../../domain/entities/profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource _dataSource;

  ProfileRepositoryImpl(this._dataSource);

  @override
  Future<ProfileEntity> fetchProfile({required String userId}) async {
    final model = await _dataSource.fetchProfile(userId: userId);
    return model.toEntity();
  }

  @override
  Future<ProfileEntity> updateProfile({
    required String userId,
    required String fullName,
    required String statusMsg,
  }) async {
    final model = await _dataSource.updateProfile(
      userId: userId,
      fullName: fullName,
      statusMsg: statusMsg,
    );
    return model.toEntity();
  }

  @override
  Future<String> uploadAvatar({
    required String userId,
    required File imageFile,
  }) => _dataSource.uploadAvatar(userId: userId, imageFile: imageFile);
}
