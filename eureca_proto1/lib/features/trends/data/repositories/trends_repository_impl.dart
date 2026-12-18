import '../../../../core/config/app_config.dart';
import '../../../dashboard/data/models/biometric_reading_model.dart';
import '../../../dashboard/domain/enums/health_enums.dart';
import '../../domain/repositories/trends_repository.dart';
import '../datasources/trends_mock_ds.dart';
import '../datasources/trends_remote_ds.dart';

class TrendsRepositoryImpl implements TrendsRepository {
  const TrendsRepositoryImpl({
    required this._config,
    required this._remoteDataSource,
    required this._mockDataSource,
    required this._userId,
  });

  final AppConfig _config;
  final TrendsRemoteDataSource _remoteDataSource;
  final TrendsMockDataSource _mockDataSource;
  final int? _userId;

  @override
  Future<List<BiometricReadingModel>> fetchHistory(TrendWindow window) {
    if (_config.useMockApi) {
      return _mockDataSource.fetchHistory(window);
    }
    final uid = _userId;
    if (uid == null) {
      return Future.value(const <BiometricReadingModel>[]);
    }
    return _remoteDataSource.fetchHistory(uid, window);
  }
}
