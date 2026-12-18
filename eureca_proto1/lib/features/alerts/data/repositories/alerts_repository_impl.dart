import '../../../../core/config/app_config.dart';
import '../../domain/repositories/alerts_repository.dart';
import '../datasources/alerts_mock_ds.dart';
import '../datasources/alerts_remote_ds.dart';
import '../models/health_alert_model.dart';

class AlertsRepositoryImpl implements AlertsRepository {
  const AlertsRepositoryImpl({
    required this._config,
    required this._remoteDataSource,
    required this._mockDataSource,
    required this._userId,
  });

  final AppConfig _config;
  final AlertsRemoteDataSource _remoteDataSource;
  final AlertsMockDataSource _mockDataSource;
  final int? _userId;

  @override
  Future<List<HealthAlertModel>> fetchAlerts() {
    if (_config.useMockApi) {
      return _mockDataSource.fetchAlerts();
    }
    final uid = _userId;
    if (uid == null) {
      return Future.value(const <HealthAlertModel>[]);
    }
    return _remoteDataSource.fetchAlerts(uid);
  }

  @override
  Future<HealthAlertModel> acknowledgeAlert(String alertId) {
    if (_config.useMockApi) {
      return _mockDataSource.acknowledgeAlert(alertId);
    }
    return _remoteDataSource.acknowledgeAlert(alertId);
  }
}
