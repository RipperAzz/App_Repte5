import '../../domain/enums/health_enums.dart';

/// Raw telemetry reading captured by the bracelet and delivered via satellite/cellular.
class BiometricReadingModel {
  const BiometricReadingModel({
    required this.id,
    required this.userId,
    required this.deviceId,
    required this.measuredAt,
    required this.receivedAt,
    required this.tempC,
    required this.hrBpm,
    required this.respRpm,
    required this.biozOhm,
    required this.stepsPerMin,
    required this.activityLevel,
    required this.fallDetected,
    required this.batteryPct,
  });

  final String id;
  final String userId;
  final String deviceId;
  final DateTime measuredAt;
  final DateTime receivedAt;
  final double tempC;
  final double hrBpm;
  final double respRpm;
  final double biozOhm;
  final int stepsPerMin;
  final ActivityLevel activityLevel;
  final bool fallDetected;
  final int batteryPct;

  factory BiometricReadingModel.fromJson(Map<String, dynamic> json) {
    return BiometricReadingModel(
      id: (json['id'] ?? '').toString(),
      userId: (json['userId'] ?? json['user_id'] ?? '').toString(),
      deviceId: (json['deviceId'] ?? json['device_id'] ?? '').toString(),
      measuredAt: DateTime.parse(
        (json['measuredAt'] ?? json['measured_at']).toString(),
      ),
      receivedAt: DateTime.parse(
        (json['receivedAt'] ?? json['received_at']).toString(),
      ),
      tempC: ((json['tempC'] ?? json['temp_c'] ?? 0) as num).toDouble(),
      hrBpm: ((json['hrBpm'] ?? json['hr_bpm'] ?? 0) as num).toDouble(),
      respRpm: ((json['respRpm'] ?? json['resp_rpm'] ?? 0) as num).toDouble(),
      biozOhm: ((json['biozOhm'] ?? json['bioz_ohm'] ?? 0) as num).toDouble(),
      stepsPerMin:
          ((json['stepsPerMin'] ?? json['steps_per_min'] ?? 0) as num).toInt(),
      activityLevel: ActivityLevel.fromJson(
        (json['activityLevel'] ?? json['activity_level'])?.toString(),
      ),
      fallDetected:
          (json['fallDetected'] ?? json['fall_detected']) == true,
      batteryPct:
          ((json['batteryPct'] ?? json['battery_pct'] ?? 0) as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'deviceId': deviceId,
    'measuredAt': measuredAt.toUtc().toIso8601String(),
    'receivedAt': receivedAt.toUtc().toIso8601String(),
    'tempC': tempC,
    'hrBpm': hrBpm,
    'respRpm': respRpm,
    'biozOhm': biozOhm,
    'stepsPerMin': stepsPerMin,
    'activityLevel': activityLevel.toJson(),
    'fallDetected': fallDetected,
    'batteryPct': batteryPct,
  };
}
