import 'ws_connector_stub.dart'
    if (dart.library.io) 'ws_connector_io.dart' as connector;

/// Streams decoded JSON events from FastAPI `WS /ws/{user_id}`.
Stream<Map<String, dynamic>> openUserWebSocket(String wsUrl) {
  return connector.connectWebSocketStream(wsUrl);
}
