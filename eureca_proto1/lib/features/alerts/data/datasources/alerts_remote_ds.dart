import '../../../../core/network/api_client.dart';
import '../../../dashboard/data/datasources/dashboard_remote_ds.dart';
import '../models/health_alert_model.dart';

/// Remote data source for fetching and acknowledging FastAPI `/api/v1/alerts/*`.
class AlertsRemoteDataSource {
  const AlertsRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<List<HealthAlertModel>> fetchAlerts(int userId) async {
    final items = await _apiClient.getJsonList('/alerts/$userId');
    return items.map(DashboardRemoteDataSource.mapNotificationToAlert).toList();
  }

  Future<HealthAlertModel> acknowledgeAlert(String alertId) async {
    final json = await _apiClient.postJson('/alerts/$alertId/ack');
    final notif = json['notification'];
    if (notif is Map) {
      return DashboardRemoteDataSource.mapNotificationToAlert(
        Map<String, dynamic>.from(notif),
      );
    }
    return DashboardRemoteDataSource.mapNotificationToAlert(json);
  }
}
