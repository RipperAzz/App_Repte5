import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/local_cache.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/dashboard_mock_ds.dart';
import '../../data/datasources/dashboard_remote_ds.dart';
import '../../data/models/dashboard_snapshot_model.dart';
import '../../data/repositories/dashboard_repository_impl.dart';
import '../../domain/enums/health_enums.dart';
import '../../domain/repositories/dashboard_repository.dart';

final dashboardMockDataSourceProvider = Provider<DashboardMockDataSource>((
  ref,
) {
  final ds = DashboardMockDataSource();
  ref.onDispose(ds.dispose);
  return ds;
});

final dashboardRemoteDataSourceProvider = Provider<DashboardRemoteDataSource>((
  ref,
) {
  return DashboardRemoteDataSource(ref.watch(apiClientProvider));
});

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final userId = ref.watch(authProvider).value?.user.id;
  return DashboardRepositoryImpl(
    config: ref.watch(appConfigProvider),
    remoteDataSource: ref.watch(dashboardRemoteDataSourceProvider),
    mockDataSource: ref.watch(dashboardMockDataSourceProvider),
    localCache: ref.watch(localCacheProvider),
    userId: userId,
  );
});

/// Live stream of [DashboardSnapshotModel] consumed by `/home`.
final dashboardProvider = StreamProvider<DashboardSnapshotModel>((ref) {
  final repository = ref.watch(dashboardRepositoryProvider);
  return repository.watchDashboard();
});

/// State exposed to the demo controls bar during mock or live presentations.
class DemoControlState {
  const DemoControlState({
    required this.isMockMode,
    required this.selectedScenario,
    required this.isAutoDemoRunning,
  });

  final bool isMockMode;
  final DemoScenario selectedScenario;
  final bool isAutoDemoRunning;

  DemoControlState copyWith({
    bool? isMockMode,
    DemoScenario? selectedScenario,
    bool? isAutoDemoRunning,
  }) {
    return DemoControlState(
      isMockMode: isMockMode ?? this.isMockMode,
      selectedScenario: selectedScenario ?? this.selectedScenario,
      isAutoDemoRunning: isAutoDemoRunning ?? this.isAutoDemoRunning,
    );
  }
}

class DemoController extends Notifier<DemoControlState> {
  @override
  DemoControlState build() {
    final repo = ref.watch(dashboardRepositoryProvider);
    final mockDs = ref.watch(dashboardMockDataSourceProvider);
    return DemoControlState(
      isMockMode: repo.isMockMode,
      selectedScenario: repo.currentScenario,
      isAutoDemoRunning: mockDs.isAutoDemoRunning,
    );
  }

  void selectScenario(DemoScenario scenario) {
    final repo = ref.read(dashboardRepositoryProvider);
    repo.selectDemoScenario(scenario);
    state = state.copyWith(
      selectedScenario: scenario,
      isAutoDemoRunning: false,
    );
  }

  /// Sends a simulated reading straight to FastAPI (`POST /telemetry/readings`) in live mode.
  Future<void> triggerLiveScenario(DemoScenario scenario) async {
    final userId = ref.read(authProvider).value?.user.id;
    if (userId == null) return;

    final remote = ref.read(dashboardRemoteDataSourceProvider);
    switch (scenario) {
      case DemoScenario.normalGreen:
        await remote.sendReading(
          userId: userId,
          tempC: 36.6,
          hrBpm: 74,
          respRpm: 15,
          biozOhm: 495.0,
          activityLevel: ActivityLevel.rest,
          stepsPerMin: 0,
          fallDetected: false,
          batteryPct: 92,
        );
      case DemoScenario.dehydrationAmber:
        await remote.sendReading(
          userId: userId,
          tempC: 37.5,
          hrBpm: 102,
          respRpm: 20,
          biozOhm: 655.0,
          activityLevel: ActivityLevel.light,
          stepsPerMin: 30,
          fallDetected: false,
          batteryPct: 84,
        );
      case DemoScenario.criticalRed:
        await remote.sendReading(
          userId: userId,
          tempC: 38.4,
          hrBpm: 148,
          respRpm: 28,
          biozOhm: 580.0,
          activityLevel: ActivityLevel.rest,
          stepsPerMin: 0,
          fallDetected: true,
          batteryPct: 76,
        );
      case DemoScenario.staleOffline:
        await remote.sendReading(
          userId: userId,
          tempC: 36.7,
          hrBpm: 76,
          respRpm: 16,
          biozOhm: 510.0,
          activityLevel: ActivityLevel.rest,
          stepsPerMin: 0,
          fallDetected: false,
          batteryPct: 12,
        );
    }
    ref.invalidate(dashboardProvider);
  }

  void toggleAutoDemo() {
    final repo = ref.read(dashboardRepositoryProvider);
    if (state.isAutoDemoRunning) {
      repo.stopAutoDemo();
      state = state.copyWith(isAutoDemoRunning: false);
    } else {
      repo.startAutoDemo(stepDuration: const Duration(seconds: 4));
      state = state.copyWith(isAutoDemoRunning: true);
    }
  }

  void refresh() {
    ref.invalidate(dashboardProvider);
  }
}

final demoControllerProvider =
    NotifierProvider<DemoController, DemoControlState>(DemoController.new);
