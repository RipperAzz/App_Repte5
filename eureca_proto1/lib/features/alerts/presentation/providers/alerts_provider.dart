import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/alerts_mock_ds.dart';
import '../../data/datasources/alerts_remote_ds.dart';
import '../../data/models/health_alert_model.dart';
import '../../data/repositories/alerts_repository_impl.dart';
import '../../domain/repositories/alerts_repository.dart';

final alertsRemoteDataSourceProvider = Provider<AlertsRemoteDataSource>((ref) {
  return AlertsRemoteDataSource(ref.watch(apiClientProvider));
});

final alertsMockDataSourceProvider = Provider<AlertsMockDataSource>((ref) {
  return AlertsMockDataSource();
});

final alertsRepositoryProvider = Provider<AlertsRepository>((ref) {
  final userId = ref.watch(authProvider).value?.user.id;
  return AlertsRepositoryImpl(
    config: ref.watch(appConfigProvider),
    remoteDataSource: ref.watch(alertsRemoteDataSourceProvider),
    mockDataSource: ref.watch(alertsMockDataSourceProvider),
    userId: userId,
  );
});

class AlertsNotifier extends AsyncNotifier<List<HealthAlertModel>> {
  @override
  Future<List<HealthAlertModel>> build() {
    return ref.watch(alertsRepositoryProvider).fetchAlerts();
  }

  /// Marks an alert as acknowledged (`Entendido` / ACK) and updates UI state.
  Future<void> acknowledgeAlert(String id) async {
    final current = state.value ?? const <HealthAlertModel>[];
    final updated = await ref.read(alertsRepositoryProvider).acknowledgeAlert(id);
    state = AsyncData(
      current.map((item) => item.id == id ? updated : item).toList(),
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(alertsRepositoryProvider).fetchAlerts(),
    );
  }
}

/// Contract provider consumed by `/alerts`.
final alertsProvider =
    AsyncNotifierProvider<AlertsNotifier, List<HealthAlertModel>>(
      AlertsNotifier.new,
    );
