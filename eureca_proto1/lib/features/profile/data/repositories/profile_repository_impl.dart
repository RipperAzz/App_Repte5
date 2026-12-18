import '../../../../core/config/app_config.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_mock_ds.dart';
import '../datasources/profile_remote_ds.dart';
import '../models/user_profile_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl({
    required this._config,
    required this._remoteDataSource,
    required this._mockDataSource,
  });

  final AppConfig _config;
  final ProfileRemoteDataSource _remoteDataSource;
  final ProfileMockDataSource _mockDataSource;

  @override
  Future<UserProfileModel> fetchProfile() {
    if (_config.useMockApi) {
      return _mockDataSource.fetchProfile();
    }
    return _remoteDataSource.fetchProfile();
  }

  @override
  Future<UserProfileModel> updateProfile(UserProfileModel profile) {
    if (_config.useMockApi) {
      return _mockDataSource.updateProfile(profile);
    }
    return _remoteDataSource.updateProfile(profile);
  }
}
