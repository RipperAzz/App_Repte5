import '../../data/models/dashboard_snapshot_model.dart';

/// Demo scenarios available for live presentation without a backend server.
enum DemoScenario {
  normalGreen('Normal (Verde)'),
  dehydrationAmber('Deshidratación (Ámbar)'),
  criticalRed('Alerta crítica (Rojo)'),
  staleOffline('Sin señal >30m');

  const DemoScenario(this.label);
  final String label;
}

/// Contract for accessing current health dashboard state and demo controls.
abstract interface class DashboardRepository {
  /// Emits dashboard snapshots as updates arrive (or from demo stream).
  Stream<DashboardSnapshotModel> watchDashboard();

  /// Fetches the latest dashboard snapshot, falling back to local cache offline.
  Future<DashboardSnapshotModel> fetchLatestSnapshot();

  /// Whether mock demo controls are active.
  bool get isMockMode;

  /// Current active demo scenario when [isMockMode] is true.
  DemoScenario get currentScenario;

  /// Switches the mock stream to a specific [scenario].
  void selectDemoScenario(DemoScenario scenario);

  /// Plays the green -> amber -> red demo progression automatically.
  void startAutoDemo({Duration stepDuration = const Duration(seconds: 4)});

  /// Stops any running auto-demo sequence.
  void stopAutoDemo();
}
