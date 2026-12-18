/// Fallback stub for targets without `dart:io` WebSocket support.
Stream<Map<String, dynamic>> connectWebSocketStream(String wsUrl) =>
    const Stream.empty();
