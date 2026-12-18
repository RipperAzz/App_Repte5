import '../../domain/enums/health_enums.dart';

/// Summarized biological parameter compared against the user's personal baseline.
class MetricSummaryModel {
  const MetricSummaryModel({
    required this.key,
    required this.label,
    required this.value,
    required this.baseline,
    required this.delta,
    required this.unit,
    required this.status,
    this.displayValue,
    this.sensorHint,
  });

  final String key;
  final String label;
  final double value;
  final double baseline;
  final double delta;
  final String unit;
  final HealthStatus status;

  /// Optional human-friendly value (e.g. 'Moderada' for activity_level).
  final String? displayValue;

  /// Optional sensor identifier for technical traceability without cluttering UI.
  final String? sensorHint;

  factory MetricSummaryModel.fromJson(Map<String, dynamic> json) {
    return MetricSummaryModel(
      key: (json['key'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      value: ((json['value'] ?? 0) as num).toDouble(),
      baseline: ((json['baseline'] ?? 0) as num).toDouble(),
      delta: ((json['delta'] ?? 0) as num).toDouble(),
      unit: (json['unit'] ?? '').toString(),
      status: HealthStatus.fromJson(json['status']?.toString()),
      displayValue:
          (json['displayValue'] ?? json['display_value'])?.toString(),
      sensorHint: (json['sensorHint'] ?? json['sensor_hint'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'key': key,
    'label': label,
    'value': value,
    'baseline': baseline,
    'delta': delta,
    'unit': unit,
    'status': status.toJson(),
    if (displayValue != null) 'displayValue': displayValue,
    if (sensorHint != null) 'sensorHint': sensorHint,
  };
}
