import '../../../dashboard/domain/enums/health_enums.dart';
import '../models/health_alert_model.dart';

/// In-memory mock data source for chronological alerts and ACK persistence.
class AlertsMockDataSource {
  AlertsMockDataSource() {
    final now = DateTime.now().toUtc();
    _alerts = [
      HealthAlertModel(
        id: 'alert-001',
        category: AlertCategory.dehydration,
        severity: HealthStatus.amber,
        title: 'Posible deshidratación leve',
        message:
            'Hemos notado que llevas rato con el pulso algo más alto de lo normal y señales de falta de agua.',
        recommendation: 'Bebe un vaso de agua y descansa unos minutos.',
        measuredAt: now.subtract(const Duration(minutes: 25)),
        receivedAt: now.subtract(const Duration(minutes: 22)),
        acknowledged: false,
        notifiedCaregiver: false,
      ),
      HealthAlertModel(
        id: 'alert-002',
        category: AlertCategory.fever,
        severity: HealthStatus.red,
        title: 'Subida importante de temperatura',
        message:
            'Tu temperatura corporal alcanzó 38.3 °C estando en reposo durante la tarde de ayer.',
        recommendation:
            'Mantente hidratado y consulta con tu médico o cuidador si vuelve a subir.',
        measuredAt: now.subtract(const Duration(hours: 19)),
        receivedAt: now.subtract(const Duration(hours: 18, minutes: 55)),
        acknowledged: true,
        acknowledgedAt: now.subtract(const Duration(hours: 18, minutes: 40)),
        notifiedCaregiver: true,
      ),
      HealthAlertModel(
        id: 'alert-003',
        category: AlertCategory.staleData,
        severity: HealthStatus.amber,
        title: 'Pausa temporal de señal',
        message:
            'La pulsera tardó más de 30 minutos en enviar datos mientras estabas en zona sin cobertura.',
        recommendation:
            'No hace falta hacer nada: la conexión se recuperó automáticamente.',
        measuredAt: now.subtract(const Duration(days: 2, hours: 3)),
        receivedAt: now.subtract(const Duration(days: 2, hours: 2)),
        acknowledged: true,
        acknowledgedAt: now.subtract(const Duration(days: 2, hours: 1)),
        notifiedCaregiver: false,
      ),
    ];
  }

  late List<HealthAlertModel> _alerts;

  Future<List<HealthAlertModel>> fetchAlerts() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final sorted = List<HealthAlertModel>.from(_alerts)
      ..sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
    return sorted;
  }

  Future<HealthAlertModel> acknowledgeAlert(String alertId) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    final index = _alerts.indexWhere((a) => a.id == alertId);
    if (index == -1) {
      throw StateError('Aviso no encontrado: $alertId');
    }
    final updated = _alerts[index].copyWith(
      acknowledged: true,
      acknowledgedAt: DateTime.now().toUtc(),
    );
    _alerts[index] = updated;
    return updated;
  }
}
