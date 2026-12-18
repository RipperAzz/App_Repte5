import '../../../alerts/data/models/health_alert_model.dart';
import '../../domain/enums/health_enums.dart';
import 'metric_summary_model.dart';

/// Telemetry and connectivity state of the wearable bracelet.
class DeviceStatusModel {
  const DeviceStatusModel({
    required this.online,
    required this.batteryPct,
    required this.lastMeasuredAt,
    required this.lastSyncedAt,
  });

  final bool online;
  final int batteryPct;

  /// Timestamp when the bracelet actually captured the biometric measurement.
  final DateTime lastMeasuredAt;

  /// Timestamp when the server received the measurement via satellite/cellular.
  final DateTime lastSyncedAt;

  /// Returns true when the latest measurement is older than [threshold] (> 30 min).
  bool isStale({
    DateTime? now,
    Duration threshold = const Duration(minutes: 30),
  }) {
    final reference = (now ?? DateTime.now()).toUtc();
    return reference.difference(lastMeasuredAt.toUtc()) > threshold;
  }

  factory DeviceStatusModel.fromJson(Map<String, dynamic> json) {
    return DeviceStatusModel(
      online: json['online'] == true,
      batteryPct:
          ((json['batteryPct'] ?? json['battery_pct'] ?? 0) as num).toInt(),
      lastMeasuredAt: DateTime.parse(
        (json['lastMeasuredAt'] ?? json['last_measured_at']).toString(),
      ),
      lastSyncedAt: DateTime.parse(
        (json['lastSyncedAt'] ?? json['last_synced_at']).toString(),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'online': online,
    'batteryPct': batteryPct,
    'lastMeasuredAt': lastMeasuredAt.toUtc().toIso8601String(),
    'lastSyncedAt': lastSyncedAt.toUtc().toIso8601String(),
  };

  DeviceStatusModel copyWith({
    bool? online,
    int? batteryPct,
    DateTime? lastMeasuredAt,
    DateTime? lastSyncedAt,
  }) {
    return DeviceStatusModel(
      online: online ?? this.online,
      batteryPct: batteryPct ?? this.batteryPct,
      lastMeasuredAt: lastMeasuredAt ?? this.lastMeasuredAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }
}

/// Complete state snapshot consumed by the `/home` screen.
class DashboardSnapshotModel {
  const DashboardSnapshotModel({
    required this.overallStatus,
    required this.headline,
    required this.recommendation,
    required this.metrics,
    this.activeAlert,
    required this.device,
    this.fromCache = false,
  });

  final HealthStatus overallStatus;
  final String headline;
  final String recommendation;
  final List<MetricSummaryModel> metrics;
  final HealthAlertModel? activeAlert;
  final DeviceStatusModel device;
  final bool fromCache;

  factory DashboardSnapshotModel.fromJson(Map<String, dynamic> json) {
    final rawMetrics = (json['metrics'] as List?) ?? const [];
    final alertJson = json['activeAlert'] ?? json['active_alert'];

    return DashboardSnapshotModel(
      overallStatus: HealthStatus.fromJson(
        (json['overallStatus'] ?? json['overall_status'])?.toString(),
      ),
      headline: (json['headline'] ?? '').toString(),
      recommendation: (json['recommendation'] ?? '').toString(),
      metrics: rawMetrics
          .whereType<Map>()
          .map((e) => MetricSummaryModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      activeAlert: alertJson is Map
          ? HealthAlertModel.fromJson(Map<String, dynamic>.from(alertJson))
          : null,
      device: DeviceStatusModel.fromJson(
        Map<String, dynamic>.from((json['device'] as Map?) ?? const {}),
      ),
      fromCache: (json['fromCache'] ?? json['from_cache']) == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'overallStatus': overallStatus.toJson(),
    'headline': headline,
    'recommendation': recommendation,
    'metrics': metrics.map((m) => m.toJson()).toList(),
    'activeAlert': activeAlert?.toJson(),
    'device': device.toJson(),
    'fromCache': fromCache,
  };

  DashboardSnapshotModel copyWith({
    HealthStatus? overallStatus,
    String? headline,
    String? recommendation,
    List<MetricSummaryModel>? metrics,
    HealthAlertModel? activeAlert,
    bool clearActiveAlert = false,
    DeviceStatusModel? device,
    bool? fromCache,
  }) {
    return DashboardSnapshotModel(
      overallStatus: overallStatus ?? this.overallStatus,
      headline: headline ?? this.headline,
      recommendation: recommendation ?? this.recommendation,
      metrics: metrics ?? this.metrics,
      activeAlert: clearActiveAlert ? null : (activeAlert ?? this.activeAlert),
      device: device ?? this.device,
      fromCache: fromCache ?? this.fromCache,
    );
  }
}
