import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Central configuration for the Eurecat 24h health monitoring app.
class AppConfig {
  const AppConfig({
    this.baseUrl = const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://127.0.0.1:8000/api/v1',
    ),
    this.useMockApi = const bool.fromEnvironment(
      'USE_MOCK_API',
      defaultValue: false,
    ),
    this.pollingInterval = const Duration(seconds: 15),
    this.staleDataThreshold = const Duration(minutes: 30),
    this.apiToken = const String.fromEnvironment(
      'API_TOKEN',
      defaultValue: '',
    ),
  });

  /// Base URL of the FastAPI backend (e.g. `http://127.0.0.1:8000/api/v1`).
  final String baseUrl;

  /// When true, repositories use local mock data sources instead of HTTP calls.
  final bool useMockApi;

  /// Interval between background refresh polls when WebSocket is disconnected.
  final Duration pollingInterval;

  /// Threshold after which bracelet readings are considered stale (> 30 min).
  final Duration staleDataThreshold;

  /// Optional static bearer token override.
  final String apiToken;

  /// Derives the root origin without `/api/v1` for WebSocket connections.
  String get rootUrl {
    final trimmed = baseUrl.replaceAll(RegExp(r'/+$'), '');
    if (trimmed.endsWith('/api/v1')) {
      return trimmed.substring(0, trimmed.length - '/api/v1'.length);
    }
    return trimmed;
  }

  /// Builds the live WebSocket URL (`WS /ws/{user_id}`) for a given user.
  String wsUrlForUser(int userId) {
    final root = rootUrl;
    if (root.startsWith('https://')) {
      return 'wss://${root.substring('https://'.length)}/ws/$userId';
    }
    if (root.startsWith('http://')) {
      return 'ws://${root.substring('http://'.length)}/ws/$userId';
    }
    return 'ws://$root/ws/$userId';
  }
}

final appConfigProvider = Provider<AppConfig>((ref) => const AppConfig());
