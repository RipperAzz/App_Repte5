import 'dart:async';

import '../../../alerts/data/models/health_alert_model.dart';
import '../../domain/enums/health_enums.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../models/dashboard_snapshot_model.dart';
import '../models/metric_summary_model.dart';

/// Mock data source with a controllable [Stream] for live presentation demos.
///
/// Allows stepping through or auto-playing:
/// `green` normal -> `amber` possible dehydration -> `red` critical alert.
class DashboardMockDataSource {
  DashboardMockDataSource() {
    _currentSnapshot = _buildScenarioSnapshot(DemoScenario.normalGreen);
  }

  final StreamController<DashboardSnapshotModel> _controller =
      StreamController<DashboardSnapshotModel>.broadcast();

  DemoScenario _currentScenario = DemoScenario.normalGreen;
  late DashboardSnapshotModel _currentSnapshot;
  Timer? _autoDemoTimer;
  bool _isAutoDemoRunning = false;

  DemoScenario get currentScenario => _currentScenario;
  bool get isAutoDemoRunning => _isAutoDemoRunning;

  /// Broadcast stream emitting the current snapshot followed by scenario updates.
  Stream<DashboardSnapshotModel> watchSnapshots() async* {
    yield _currentSnapshot;
    yield* _controller.stream;
  }

  Future<DashboardSnapshotModel> fetchLatestSnapshot() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    _currentSnapshot = _buildScenarioSnapshot(_currentScenario);
    return _currentSnapshot;
  }

  void selectScenario(DemoScenario scenario) {
    stopAutoDemo();
    _emitScenario(scenario);
  }

  void startAutoDemo({Duration stepDuration = const Duration(seconds: 4)}) {
    stopAutoDemo();
    const sequence = <DemoScenario>[
      DemoScenario.normalGreen,
      DemoScenario.dehydrationAmber,
      DemoScenario.criticalRed,
    ];
    var stepIndex = 0;
    _isAutoDemoRunning = true;
    _emitScenario(sequence[stepIndex]);

    _autoDemoTimer = Timer.periodic(stepDuration, (timer) {
      stepIndex++;
      if (stepIndex >= sequence.length) {
        stopAutoDemo();
        return;
      }
      _emitScenario(sequence[stepIndex]);
    });
  }

  void stopAutoDemo() {
    _autoDemoTimer?.cancel();
    _autoDemoTimer = null;
    _isAutoDemoRunning = false;
  }

  void dispose() {
    stopAutoDemo();
    _controller.close();
  }

  void _emitScenario(DemoScenario scenario) {
    _currentScenario = scenario;
    _currentSnapshot = _buildScenarioSnapshot(scenario);
    if (!_controller.isClosed) {
      _controller.add(_currentSnapshot);
    }
  }

  DashboardSnapshotModel _buildScenarioSnapshot(DemoScenario scenario) {
    final now = DateTime.now().toUtc();

    switch (scenario) {
      case DemoScenario.normalGreen:
        return DashboardSnapshotModel(
          overallStatus: HealthStatus.green,
          headline: 'Todo en tus valores habituales',
          recommendation:
              'Sigue con tu ritmo normal y recuerda beber agua de forma regular.',
          metrics: const [
            MetricSummaryModel(
              key: 'temp_c',
              label: 'Temperatura corporal',
              value: 36.6,
              baseline: 36.5,
              delta: 0.1,
              unit: '°C',
              status: HealthStatus.green,
              sensorHint: 'TMP117',
            ),
            MetricSummaryModel(
              key: 'hr_bpm',
              label: 'Ritmo cardíaco',
              value: 71,
              baseline: 70,
              delta: 1,
              unit: 'lpm',
              status: HealthStatus.green,
              sensorHint: 'MAX30001 ECG',
            ),
            MetricSummaryModel(
              key: 'resp_rpm',
              label: 'Frecuencia respiratoria',
              value: 15,
              baseline: 15,
              delta: 0,
              unit: 'rpm',
              status: HealthStatus.green,
              sensorHint: 'MAX30001 BioZ',
            ),
            MetricSummaryModel(
              key: 'activity_level',
              label: 'Actividad física',
              value: 1,
              baseline: 1,
              delta: 0,
              unit: '',
              status: HealthStatus.green,
              displayValue: 'Ligera',
              sensorHint: 'LIS2DW12',
            ),
            MetricSummaryModel(
              key: 'dehydration_index',
              label: 'Nivel de hidratación',
              value: 12,
              baseline: 10,
              delta: 2,
              unit: '% riesgo',
              status: HealthStatus.green,
              displayValue: 'Óptima',
              sensorHint: 'BioZ + Pulso + Temp',
            ),
          ],
          activeAlert: null,
          device: DeviceStatusModel(
            online: true,
            batteryPct: 86,
            lastMeasuredAt: now.subtract(const Duration(minutes: 4)),
            lastSyncedAt: now.subtract(const Duration(minutes: 2)),
          ),
          fromCache: false,
        );

      case DemoScenario.dehydrationAmber:
        final measured = now.subtract(const Duration(minutes: 6));
        final received = now.subtract(const Duration(minutes: 3));
        return DashboardSnapshotModel(
          overallStatus: HealthStatus.amber,
          headline: 'Posible deshidratación leve',
          recommendation:
              'Bebe un vaso de agua ahora, descansa a la sombra y evita esfuerzos.',
          metrics: const [
            MetricSummaryModel(
              key: 'temp_c',
              label: 'Temperatura corporal',
              value: 37.3,
              baseline: 36.5,
              delta: 0.8,
              unit: '°C',
              status: HealthStatus.amber,
              sensorHint: 'TMP117',
            ),
            MetricSummaryModel(
              key: 'hr_bpm',
              label: 'Ritmo cardíaco',
              value: 89,
              baseline: 70,
              delta: 19,
              unit: 'lpm',
              status: HealthStatus.amber,
              sensorHint: 'MAX30001 ECG',
            ),
            MetricSummaryModel(
              key: 'resp_rpm',
              label: 'Frecuencia respiratoria',
              value: 19,
              baseline: 15,
              delta: 4,
              unit: 'rpm',
              status: HealthStatus.green,
              sensorHint: 'MAX30001 BioZ',
            ),
            MetricSummaryModel(
              key: 'activity_level',
              label: 'Actividad física',
              value: 2,
              baseline: 1,
              delta: 1,
              unit: '',
              status: HealthStatus.green,
              displayValue: 'Moderada',
              sensorHint: 'LIS2DW12',
            ),
            MetricSummaryModel(
              key: 'dehydration_index',
              label: 'Nivel de hidratación',
              value: 58,
              baseline: 10,
              delta: 48,
              unit: '% riesgo',
              status: HealthStatus.amber,
              displayValue: 'Hidratación baja',
              sensorHint: 'BioZ + Pulso + Temp',
            ),
          ],
          activeAlert: HealthAlertModel(
            id: 'demo-amber-dehydration',
            category: AlertCategory.dehydration,
            severity: HealthStatus.amber,
            title: 'Señales tempranas de deshidratación',
            message:
                'Tu pulso ha subido respecto a tu valor habitual y tu hidratación ha bajado.',
            recommendation:
                'Toma agua poco a poco y permanece en un lugar fresco durante 20 minutos.',
            measuredAt: measured,
            receivedAt: received,
            acknowledged: false,
            notifiedCaregiver: false,
          ),
          device: DeviceStatusModel(
            online: true,
            batteryPct: 79,
            lastMeasuredAt: measured,
            lastSyncedAt: received,
          ),
          fromCache: false,
        );

      case DemoScenario.criticalRed:
        final measured = now.subtract(const Duration(minutes: 2));
        final received = now.subtract(const Duration(minutes: 1));
        return DashboardSnapshotModel(
          overallStatus: HealthStatus.red,
          headline: 'Atención urgente recomendada',
          recommendation:
              'Detén cualquier actividad, refréscate de inmediato y contacta con tu cuidador o el 112 si te sientes mareado.',
          metrics: const [
            MetricSummaryModel(
              key: 'temp_c',
              label: 'Temperatura corporal',
              value: 38.4,
              baseline: 36.5,
              delta: 1.9,
              unit: '°C',
              status: HealthStatus.red,
              sensorHint: 'TMP117',
            ),
            MetricSummaryModel(
              key: 'hr_bpm',
              label: 'Ritmo cardíaco',
              value: 112,
              baseline: 70,
              delta: 42,
              unit: 'lpm',
              status: HealthStatus.red,
              sensorHint: 'MAX30001 ECG',
            ),
            MetricSummaryModel(
              key: 'resp_rpm',
              label: 'Frecuencia respiratoria',
              value: 25,
              baseline: 15,
              delta: 10,
              unit: 'rpm',
              status: HealthStatus.amber,
              sensorHint: 'MAX30001 BioZ',
            ),
            MetricSummaryModel(
              key: 'activity_level',
              label: 'Actividad física',
              value: 0,
              baseline: 1,
              delta: -1,
              unit: '',
              status: HealthStatus.green,
              displayValue: 'Reposo',
              sensorHint: 'LIS2DW12',
            ),
            MetricSummaryModel(
              key: 'dehydration_index',
              label: 'Nivel de hidratación',
              value: 84,
              baseline: 10,
              delta: 74,
              unit: '% riesgo',
              status: HealthStatus.red,
              displayValue: 'Riesgo alto',
              sensorHint: 'BioZ + Pulso + Temp',
            ),
          ],
          activeAlert: HealthAlertModel(
            id: 'demo-red-critical',
            category: AlertCategory.dehydration,
            severity: HealthStatus.red,
            title: 'Deshidratación severa y sobrecarga térmica',
            message:
                'Temperatura corporal elevada (38.4 °C) junto con pulso alto en reposo (112 lpm).',
            recommendation:
                'Siéntate en un lugar fresco, bebe agua y avisa a tu contacto de confianza.',
            measuredAt: measured,
            receivedAt: received,
            acknowledged: false,
            notifiedCaregiver: true,
          ),
          device: DeviceStatusModel(
            online: true,
            batteryPct: 74,
            lastMeasuredAt: measured,
            lastSyncedAt: received,
          ),
          fromCache: false,
        );

      case DemoScenario.staleOffline:
        final measured = now.subtract(const Duration(minutes: 47));
        final received = now.subtract(const Duration(minutes: 42));
        return DashboardSnapshotModel(
          overallStatus: HealthStatus.unknown,
          headline: 'Lecturas sin actualizar desde hace 47 min',
          recommendation:
              'Comprueba que llevas puesta la pulsera y que tiene batería suficiente.',
          metrics: const [
            MetricSummaryModel(
              key: 'temp_c',
              label: 'Temperatura corporal',
              value: 36.7,
              baseline: 36.5,
              delta: 0.2,
              unit: '°C',
              status: HealthStatus.unknown,
              sensorHint: 'TMP117',
            ),
            MetricSummaryModel(
              key: 'hr_bpm',
              label: 'Ritmo cardíaco',
              value: 74,
              baseline: 70,
              delta: 4,
              unit: 'lpm',
              status: HealthStatus.unknown,
              sensorHint: 'MAX30001 ECG',
            ),
            MetricSummaryModel(
              key: 'resp_rpm',
              label: 'Frecuencia respiratoria',
              value: 16,
              baseline: 15,
              delta: 1,
              unit: 'rpm',
              status: HealthStatus.unknown,
              sensorHint: 'MAX30001 BioZ',
            ),
            MetricSummaryModel(
              key: 'activity_level',
              label: 'Actividad física',
              value: 0,
              baseline: 1,
              delta: -1,
              unit: '',
              status: HealthStatus.unknown,
              displayValue: 'Reposo',
              sensorHint: 'LIS2DW12',
            ),
            MetricSummaryModel(
              key: 'dehydration_index',
              label: 'Nivel de hidratación',
              value: 18,
              baseline: 10,
              delta: 8,
              unit: '% riesgo',
              status: HealthStatus.unknown,
              displayValue: 'Último dato',
              sensorHint: 'BioZ + Pulso + Temp',
            ),
          ],
          activeAlert: HealthAlertModel(
            id: 'demo-stale-data',
            category: AlertCategory.staleData,
            severity: HealthStatus.amber,
            title: 'Más de 30 minutos sin nuevos datos',
            message:
                'La pulsera no ha podido enviar mediciones recientes por satélite o red móvil.',
            recommendation:
                'Se muestran los últimos datos guardados en el teléfono.',
            measuredAt: measured,
            receivedAt: received,
            acknowledged: false,
            notifiedCaregiver: false,
          ),
          device: DeviceStatusModel(
            online: false,
            batteryPct: 19,
            lastMeasuredAt: measured,
            lastSyncedAt: received,
          ),
          fromCache: true,
        );
    }
  }
}
