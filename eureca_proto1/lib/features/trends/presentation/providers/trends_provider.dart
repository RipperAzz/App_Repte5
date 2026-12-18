import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../dashboard/data/models/biometric_reading_model.dart';
import '../../../dashboard/domain/enums/health_enums.dart';
import '../../data/datasources/trends_mock_ds.dart';
import '../../data/datasources/trends_remote_ds.dart';
import '../../data/repositories/trends_repository_impl.dart';
import '../../domain/repositories/trends_repository.dart';

/// Selectable biological parameter displayed on the `/trends` chart.
enum TrendMetricKind {
  heartRate('Ritme cardíac', 'bpm', 70.0, 58.0, 82.0),
  temperature('Temperatura', '°C', 36.5, 36.1, 37.0),
  respiration('Respiració', 'rpm', 15.0, 12.0, 18.0),
  bioz('Hidratació (BioZ)', 'Ω', 515.0, 495.0, 535.0);

  const TrendMetricKind(
    this.label,
    this.unit,
    this.baseline,
    this.normalMin,
    this.normalMax,
  );

  final String label;
  final String unit;
  final double baseline;
  final double normalMin;
  final double normalMax;

  double extractValue(BiometricReadingModel reading) {
    return switch (this) {
      TrendMetricKind.heartRate => reading.hrBpm,
      TrendMetricKind.temperature => reading.tempC,
      TrendMetricKind.respiration => reading.respRpm,
      TrendMetricKind.bioz => reading.biozOhm,
    };
  }
}

final trendsRemoteDataSourceProvider = Provider<TrendsRemoteDataSource>((ref) {
  return TrendsRemoteDataSource(ref.watch(apiClientProvider));
});

final trendsMockDataSourceProvider = Provider<TrendsMockDataSource>((ref) {
  return TrendsMockDataSource();
});

final trendsRepositoryProvider = Provider<TrendsRepository>((ref) {
  final userId = ref.watch(authProvider).value?.user.id;
  return TrendsRepositoryImpl(
    config: ref.watch(appConfigProvider),
    remoteDataSource: ref.watch(trendsRemoteDataSourceProvider),
    mockDataSource: ref.watch(trendsMockDataSourceProvider),
    userId: userId,
  );
});

/// Contract provider consumed by `/trends`: `historyProvider(window)`.
final historyProvider =
    FutureProvider.family<List<BiometricReadingModel>, TrendWindow>((
      ref,
      window,
    ) {
      return ref.watch(trendsRepositoryProvider).fetchHistory(window);
    });

class SelectedTrendWindowNotifier extends Notifier<TrendWindow> {
  @override
  TrendWindow build() => TrendWindow.h24;

  void select(TrendWindow window) => state = window;
}

final selectedTrendWindowProvider =
    NotifierProvider<SelectedTrendWindowNotifier, TrendWindow>(
      SelectedTrendWindowNotifier.new,
    );

class SelectedTrendMetricNotifier extends Notifier<TrendMetricKind> {
  @override
  TrendMetricKind build() => TrendMetricKind.heartRate;

  void select(TrendMetricKind metric) => state = metric;
}

final selectedTrendMetricProvider =
    NotifierProvider<SelectedTrendMetricNotifier, TrendMetricKind>(
      SelectedTrendMetricNotifier.new,
    );
