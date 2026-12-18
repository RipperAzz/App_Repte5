import 'package:eureca_proto1/core/storage/local_cache.dart';
import 'package:eureca_proto1/features/alerts/data/models/health_alert_model.dart';
import 'package:eureca_proto1/features/dashboard/data/datasources/dashboard_mock_ds.dart';
import 'package:eureca_proto1/features/dashboard/data/models/biometric_reading_model.dart';
import 'package:eureca_proto1/features/dashboard/data/models/dashboard_snapshot_model.dart';
import 'package:eureca_proto1/features/dashboard/data/models/metric_summary_model.dart';
import 'package:eureca_proto1/features/dashboard/domain/enums/health_enums.dart';
import 'package:eureca_proto1/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:eureca_proto1/features/profile/data/models/user_profile_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Models JSON serialization & device staleness', () {
    test('DeviceStatusModel.isStale detects readings older than 30 min', () {
      final now = DateTime.utc(2026, 12, 17, 18, 0);
      final freshDevice = DeviceStatusModel(
        online: true,
        batteryPct: 80,
        lastMeasuredAt: now.subtract(const Duration(minutes: 10)),
        lastSyncedAt: now.subtract(const Duration(minutes: 5)),
      );
      final staleDevice = DeviceStatusModel(
        online: false,
        batteryPct: 20,
        lastMeasuredAt: now.subtract(const Duration(minutes: 31)),
        lastSyncedAt: now.subtract(const Duration(minutes: 28)),
      );

      expect(freshDevice.isStale(now: now), isFalse);
      expect(staleDevice.isStale(now: now), isTrue);
    });

    test('DashboardSnapshotModel roundtrips through JSON', () {
      final now = DateTime.utc(2026, 12, 17, 18, 0);
      final snapshot = DashboardSnapshotModel(
        overallStatus: HealthStatus.amber,
        headline: 'Posible deshidratación leve',
        recommendation: 'Bebe agua.',
        metrics: const [
          MetricSummaryModel(
            key: 'temp_c',
            label: 'Temperatura corporal',
            value: 37.3,
            baseline: 36.5,
            delta: 0.8,
            unit: '°C',
            status: HealthStatus.amber,
          ),
        ],
        activeAlert: HealthAlertModel(
          id: 'a1',
          category: AlertCategory.dehydration,
          severity: HealthStatus.amber,
          title: 'Hidratación baja',
          message: 'Pulso elevado',
          recommendation: 'Bebe agua',
          measuredAt: now.subtract(const Duration(minutes: 5)),
          receivedAt: now,
          acknowledged: false,
          notifiedCaregiver: true,
        ),
        device: DeviceStatusModel(
          online: true,
          batteryPct: 75,
          lastMeasuredAt: now.subtract(const Duration(minutes: 5)),
          lastSyncedAt: now,
        ),
        fromCache: false,
      );

      final parsed = DashboardSnapshotModel.fromJson(snapshot.toJson());
      expect(parsed.overallStatus, HealthStatus.amber);
      expect(parsed.metrics.single.key, 'temp_c');
      expect(parsed.activeAlert?.notifiedCaregiver, isTrue);
      expect(parsed.device.batteryPct, 75);
    });

    test('BiometricReadingModel and UserProfileModel roundtrip JSON', () {
      final now = DateTime.utc(2026, 12, 17, 18, 0);
      final reading = BiometricReadingModel(
        id: 'r1',
        userId: 'u1',
        deviceId: 'd1',
        measuredAt: now.subtract(const Duration(minutes: 3)),
        receivedAt: now,
        tempC: 36.6,
        hrBpm: 72,
        respRpm: 15,
        biozOhm: 512.5,
        stepsPerMin: 18,
        activityLevel: ActivityLevel.light,
        fallDetected: false,
        batteryPct: 90,
      );

      final parsedReading = BiometricReadingModel.fromJson(reading.toJson());
      expect(parsedReading.activityLevel, ActivityLevel.light);
      expect(parsedReading.biozOhm, 512.5);

      const profile = UserProfileModel(
        id: 'u1',
        displayName: 'María',
        profileType: UserProfileType.heatWorker,
        sharingEnabled: true,
        caregivers: [
          CaregiverContactModel(
            id: 'c1',
            name: 'Carlos',
            relation: 'Hijo',
            phoneOrEmail: '600123123',
            receiveAmberAlerts: true,
            receiveRedAlerts: true,
          ),
        ],
      );

      final parsedProfile = UserProfileModel.fromJson(profile.toJson());
      expect(parsedProfile.profileType, UserProfileType.heatWorker);
      expect(parsedProfile.caregivers.single.receiveAmberAlerts, isTrue);
    });
  });

  group('LocalCache & Mock stream', () {
    test('LocalCache saves and restores snapshot marked fromCache=true', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cache = LocalCache(prefs);

      final mockDs = DashboardMockDataSource();
      addTearDown(mockDs.dispose);

      final fresh = await mockDs.fetchLatestSnapshot();
      expect(fresh.fromCache, isFalse);

      await cache.saveDashboardSnapshot(fresh);
      final loaded = await cache.loadDashboardSnapshot();

      expect(loaded, isNotNull);
      expect(loaded!.fromCache, isTrue);
      expect(loaded.headline, fresh.headline);
    });

    test('DashboardMockDataSource emits green -> amber -> red scenario updates', () async {
      final mockDs = DashboardMockDataSource();
      addTearDown(mockDs.dispose);

      final emitted = <HealthStatus>[];
      final sub = mockDs.watchSnapshots().listen((s) => emitted.add(s.overallStatus));

      await Future<void>.delayed(const Duration(milliseconds: 20));
      mockDs.selectScenario(DemoScenario.dehydrationAmber);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      mockDs.selectScenario(DemoScenario.criticalRed);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      await sub.cancel();

      expect(emitted, [
        HealthStatus.green,
        HealthStatus.amber,
        HealthStatus.red,
      ]);
    });
  });
}
