import 'dart:async';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/ws_client.dart';
import '../../../../core/storage/local_cache.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_mock_ds.dart';
import '../datasources/dashboard_remote_ds.dart';
import '../models/dashboard_snapshot_model.dart';

/// Coordinates remote/mock dashboard sources, live WebSocket updates, and [LocalCache].
class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl({
    required this._config,
    required this._remoteDataSource,
    required this._mockDataSource,
    required this._localCache,
    required this._userId,
  });

  final AppConfig _config;
  final DashboardRemoteDataSource _remoteDataSource;
  final DashboardMockDataSource _mockDataSource;
  final LocalCache _localCache;
  final int? _userId;

  @override
  bool get isMockMode => _config.useMockApi;

  @override
  DemoScenario get currentScenario => _mockDataSource.currentScenario;

  @override
  Stream<DashboardSnapshotModel> watchDashboard() async* {
    if (_config.useMockApi) {
      await for (final snapshot in _mockDataSource.watchSnapshots()) {
        await _localCache.saveDashboardSnapshot(snapshot);
        yield snapshot;
      }
      return;
    }

    final uid = _userId;
    if (uid == null) {
      return;
    }

    final cached = await _localCache.loadDashboardSnapshot();
    if (cached != null) {
      yield cached;
    }

    yield await fetchLatestSnapshot();

    final controller = StreamController<DashboardSnapshotModel>();
    StreamSubscription<Map<String, dynamic>>? wsSub;
    Timer? pollTimer;

    Future<void> refreshFromHttp() async {
      try {
        final fresh = await fetchLatestSnapshot();
        if (!controller.isClosed) {
          controller.add(fresh);
        }
      } catch (_) {}
    }

    wsSub = openUserWebSocket(_config.wsUrlForUser(uid)).listen(
      (event) {
        final type = event['event']?.toString();
        if (type == 'telemetry_update' ||
            type == 'alert' ||
            type == 'emergency_escalated_112') {
          unawaited(refreshFromHttp());
        }
      },
      onError: (_) {},
    );

    pollTimer = Timer.periodic(_config.pollingInterval, (_) {
      unawaited(refreshFromHttp());
    });

    controller.onCancel = () async {
      pollTimer?.cancel();
      await wsSub?.cancel();
    };

    yield* controller.stream;
  }

  @override
  Future<DashboardSnapshotModel> fetchLatestSnapshot() async {
    if (_config.useMockApi) {
      final snapshot = await _mockDataSource.fetchLatestSnapshot();
      await _localCache.saveDashboardSnapshot(snapshot);
      return snapshot;
    }

    final uid = _userId;
    if (uid == null) {
      throw StateError('No authenticated user for telemetry fetch.');
    }

    try {
      final fresh = await _remoteDataSource.fetchLatestSnapshot(uid);
      await _localCache.saveDashboardSnapshot(fresh);
      return fresh;
    } catch (_) {
      final cached = await _localCache.loadDashboardSnapshot();
      if (cached != null) {
        return cached;
      }
      rethrow;
    }
  }

  @override
  void selectDemoScenario(DemoScenario scenario) {
    if (_config.useMockApi) {
      _mockDataSource.selectScenario(scenario);
    }
  }

  @override
  void startAutoDemo({Duration stepDuration = const Duration(seconds: 4)}) {
    if (_config.useMockApi) {
      _mockDataSource.startAutoDemo(stepDuration: stepDuration);
    }
  }

  @override
  void stopAutoDemo() {
    if (_config.useMockApi) {
      _mockDataSource.stopAutoDemo();
    }
  }
}
