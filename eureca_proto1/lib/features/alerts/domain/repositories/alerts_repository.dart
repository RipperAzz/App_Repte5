import '../../data/models/health_alert_model.dart';

/// Contract for reading and acknowledging health alerts.
abstract interface class AlertsRepository {
  Future<List<HealthAlertModel>> fetchAlerts();

  Future<HealthAlertModel> acknowledgeAlert(String alertId);
}
