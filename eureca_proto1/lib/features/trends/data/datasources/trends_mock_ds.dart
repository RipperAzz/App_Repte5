import 'dart:math' as math;

import '../../../dashboard/data/models/biometric_reading_model.dart';
import '../../../dashboard/domain/enums/health_enums.dart';

/// Deterministic mock history generator for 24h, 7d, and 30d windows.
class TrendsMockDataSource {
  Future<List<BiometricReadingModel>> fetchHistory(TrendWindow window) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final now = DateTime.now().toUtc();

    final (count, step) = switch (window) {
      TrendWindow.h24 => (24, const Duration(hours: 1)),
      TrendWindow.d7 => (28, const Duration(hours: 6)),
      TrendWindow.d30 => (30, const Duration(days: 1)),
    };

    return List<BiometricReadingModel>.generate(count, (index) {
      final offset = (count - 1 - index);
      final measuredAt = now.subtract(step * offset);
      final receivedAt = measuredAt.add(const Duration(minutes: 2));
      final wave = math.sin(index * 0.45);
      final secondaryWave = math.cos(index * 0.3);

      // Gentle realistic variation with a mild afternoon/recent hydration dip.
      final tempC = 36.5 + (wave * 0.25) + (index > count - 4 ? 0.35 : 0.0);
      final hrBpm = 70 + (wave * 6.5) + (secondaryWave * 3.0) + (index > count - 3 ? 8 : 0);
      final respRpm = 15 + (wave * 1.4) + (index > count - 3 ? 2 : 0);
      final biozOhm = 515 + (secondaryWave * 12) + (index > count - 4 ? 28 : 0);
      final stepsPerMin = math.max(0, (22 + wave * 20).round());

      final activity = switch (stepsPerMin) {
        < 10 => ActivityLevel.rest,
        < 25 => ActivityLevel.light,
        < 40 => ActivityLevel.moderate,
        _ => ActivityLevel.high,
      };

      return BiometricReadingModel(
        id: '${window.apiValue}-$index',
        userId: 'user-demo-01',
        deviceId: 'eurecat-band-01',
        measuredAt: measuredAt,
        receivedAt: receivedAt,
        tempC: double.parse(tempC.toStringAsFixed(1)),
        hrBpm: double.parse(hrBpm.toStringAsFixed(0)),
        respRpm: double.parse(respRpm.toStringAsFixed(1)),
        biozOhm: double.parse(biozOhm.toStringAsFixed(1)),
        stepsPerMin: stepsPerMin,
        activityLevel: activity,
        fallDetected: false,
        batteryPct: math.max(25, 95 - (index % 30)),
      );
    });
  }
}
