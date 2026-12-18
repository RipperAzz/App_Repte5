import '../../../../core/network/api_client.dart';
import '../../../alerts/data/models/health_alert_model.dart';
import '../../domain/enums/health_enums.dart';
import '../models/biometric_reading_model.dart';
import '../models/dashboard_snapshot_model.dart';
import '../models/metric_summary_model.dart';

/// Remote data source consuming FastAPI `/api/v1/telemetry/*`.
class DashboardRemoteDataSource {
  const DashboardRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  /// Fetches `GET /api/v1/telemetry/{user_id}/latest` and maps it to [DashboardSnapshotModel].
  Future<DashboardSnapshotModel> fetchLatestSnapshot(int userId) async {
    final json = await _apiClient.getJson('/telemetry/$userId/latest');
    return mapLatestResponseToSnapshot(json);
  }

  /// Sends a simulated reading via `POST /api/v1/telemetry/readings`.
  Future<Map<String, dynamic>> sendReading({
    required int userId,
    required double tempC,
    required int hrBpm,
    required int respRpm,
    required double biozOhm,
    required ActivityLevel activityLevel,
    int stepsPerMin = 0,
    bool fallDetected = false,
    int batteryPct = 90,
    bool parentReachable = true,
  }) {
    return _apiClient.postJson(
      '/telemetry/readings',
      body: {
        'user_id': userId,
        'temp_c': tempC,
        'hr_bpm': hrBpm,
        'resp_rpm': respRpm,
        'bioz_ohm': biozOhm,
        'activity_level': activityLevel.toJson(),
        'steps_per_min': stepsPerMin,
        'fall_detected': fallDetected,
        'battery_pct': batteryPct,
        'parent_reachable': parentReachable,
      },
    );
  }

  static DashboardSnapshotModel mapLatestResponseToSnapshot(
    Map<String, dynamic> json,
  ) {
    final status = HealthStatus.fromJson(
      (json['current_status'] ?? json['status'])?.toString(),
    );
    final rawReading = json['reading'];
    final rawAlert = json['active_alert'];

    if (rawReading is! Map) {
      final now = DateTime.now().toUtc();
      return DashboardSnapshotModel(
        overallStatus: HealthStatus.unknown,
        headline: 'Esperant lectures de la polsera',
        recommendation:
            'Connecta el simulador o la polsera per veure els teus indicadors en directe.',
        metrics: const [
          MetricSummaryModel(
            key: 'temp_c',
            label: 'Temperatura',
            value: 36.5,
            baseline: 36.5,
            delta: 0.0,
            unit: '°C',
            status: HealthStatus.unknown,
          ),
          MetricSummaryModel(
            key: 'hr_bpm',
            label: 'Ritme cardíac',
            value: 0,
            baseline: 72,
            delta: 0,
            unit: 'bpm',
            status: HealthStatus.unknown,
          ),
        ],
        device: DeviceStatusModel(
          online: false,
          batteryPct: 100,
          lastMeasuredAt: now,
          lastSyncedAt: now,
        ),
        fromCache: false,
      );
    }

    final reading = BiometricReadingModel.fromJson(
      Map<String, dynamic>.from(rawReading),
    );
    final alert = rawAlert is Map
        ? mapNotificationToAlert(Map<String, dynamic>.from(rawAlert))
        : null;

    final tempStatus = reading.tempC >= 39.5 || reading.tempC <= 34.5
        ? HealthStatus.red
        : (reading.tempC >= 37.6 || reading.tempC <= 35.4)
            ? HealthStatus.amber
            : HealthStatus.green;

    final hrStatus = (reading.activityLevel == ActivityLevel.rest &&
            (reading.hrBpm > 140 || reading.hrBpm < 40))
        ? HealthStatus.red
        : (reading.activityLevel == ActivityLevel.rest && reading.hrBpm > 105)
            ? HealthStatus.amber
            : HealthStatus.green;

    final respStatus = (reading.respRpm >= 35 || reading.respRpm <= 6)
        ? HealthStatus.red
        : (reading.activityLevel == ActivityLevel.rest && reading.respRpm >= 24)
            ? HealthStatus.amber
            : HealthStatus.green;

    final biozStatus = reading.biozOhm >= 620
        ? HealthStatus.blue
        : reading.biozOhm >= 600
            ? HealthStatus.amber
            : HealthStatus.green;

    final headline = switch (status) {
      HealthStatus.green => 'Tot dins els valors habituals',
      HealthStatus.blue => 'Possible deshidratació detectada',
      HealthStatus.amber => 'Precaució en els indicadors',
      HealthStatus.red => 'Atenció urgent recomanada',
      HealthStatus.unknown => 'Sense dades recents',
    };

    final recommendation = alert?.message ??
        switch (status) {
          HealthStatus.green =>
            'Els teus paràmetres biomètrics es mantenen estables.',
          HealthStatus.blue =>
            'Bioimpedància elevada amb deriva tèrmica. Beu aigua i descansa.',
          HealthStatus.amber =>
            'Revisa els indicadors amb lleugera variació i evita esforços intensos.',
          HealthStatus.red =>
            'S’ha notificat els tutors vinculats. Confirma la lectura si estàs bé.',
          HealthStatus.unknown =>
            'Encara no hi ha lectures rebudes de la polsera.',
        };

    return DashboardSnapshotModel(
      overallStatus: status,
      headline: headline,
      recommendation: recommendation,
      metrics: [
        MetricSummaryModel(
          key: 'temp_c',
          label: 'Temperatura',
          value: reading.tempC,
          baseline: 36.5,
          delta: double.parse((reading.tempC - 36.5).toStringAsFixed(1)),
          unit: '°C',
          status: tempStatus,
        ),
        MetricSummaryModel(
          key: 'hr_bpm',
          label: 'Ritme cardíac',
          value: reading.hrBpm,
          baseline: 72,
          delta: double.parse((reading.hrBpm - 72).toStringAsFixed(0)),
          unit: 'bpm',
          status: hrStatus,
        ),
        MetricSummaryModel(
          key: 'resp_rpm',
          label: 'Freqüència respiratòria',
          value: reading.respRpm,
          baseline: 15,
          delta: double.parse((reading.respRpm - 15).toStringAsFixed(0)),
          unit: 'rpm',
          status: respStatus,
        ),
        MetricSummaryModel(
          key: 'bioz_ohm',
          label: 'Hidratació (BioZ)',
          value: reading.biozOhm,
          baseline: 505,
          delta: double.parse((reading.biozOhm - 505).toStringAsFixed(0)),
          unit: 'Ω',
          status: biozStatus,
        ),
        MetricSummaryModel(
          key: 'activity',
          label: 'Activitat física',
          value: reading.stepsPerMin.toDouble(),
          baseline: 0,
          delta: reading.stepsPerMin.toDouble(),
          unit: 'passes/min',
          status: reading.fallDetected ? HealthStatus.red : HealthStatus.green,
          displayValue: reading.fallDetected
              ? 'Caiguda!'
              : '${reading.activityLevel.displayLabel} (${reading.stepsPerMin} p/m)',
        ),
      ],
      activeAlert: alert,
      device: DeviceStatusModel(
        online: true,
        batteryPct: reading.batteryPct,
        lastMeasuredAt: reading.measuredAt,
        lastSyncedAt: reading.receivedAt,
      ),
      fromCache: false,
    );
  }

  static HealthAlertModel mapNotificationToAlert(Map<String, dynamic> json) {
    final type = (json['type'] ?? '').toString();
    final status = HealthStatus.fromJson(json['status']?.toString());
    final createdAtRaw = (json['created_at'] ?? json['createdAt'] ?? DateTime.now().toUtc().toIso8601String()).toString();
    final createdAt = DateTime.tryParse(createdAtRaw) ?? DateTime.now().toUtc();
    final emergencyCalled = json['emergency_called'] == true;

    final title = switch (type) {
      'DEHYDRATION' => 'Possible deshidratació',
      'EMERGENCY' => 'Alerta d’emergència',
      'EMERGENCY_ESCALATED_112' => 'Escalament simulat al 112',
      'WARNING' => 'Precaució biomètrica',
      _ => 'Avís de salut',
    };

    final recommendation = emergencyCalled
        ? 'S’ha activat l’avís simulat al 112 per manca de resposta dels tutors.'
        : switch (status) {
            HealthStatus.red => 'Confirma l’estat amb el botó Entès o contacta immediatament.',
            HealthStatus.blue => 'Hidrata’t amb aigua i reposa a l’ombra.',
            HealthStatus.amber => 'Vigila l’evolució durant els pròxims minuts.',
            _ => 'Tot correcte.',
          };

    return HealthAlertModel(
      id: (json['id'] ?? '').toString(),
      category: AlertCategory.fromJson(type),
      severity: status,
      title: title,
      message: (json['content'] ?? json['message'] ?? '').toString(),
      recommendation: recommendation,
      measuredAt: createdAt,
      receivedAt: createdAt,
      acknowledged: (json['is_read'] ?? json['acknowledged']) == true,
      notifiedCaregiver:
          (json['parent_notified'] ?? json['notified_caregiver']) == true,
    );
  }
}
