import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Connects to FastAPI `WS /ws/{user_id}` on IO platforms (Linux, Android, iOS, macOS).
Stream<Map<String, dynamic>> connectWebSocketStream(String wsUrl) async* {
  final socket = await WebSocket.connect(wsUrl);
  final pingTimer = Timer.periodic(const Duration(seconds: 25), (_) {
    if (socket.readyState == WebSocket.open) {
      socket.add('ping');
    }
  });

  try {
    await for (final event in socket) {
      if (event is String) {
        final decoded = jsonDecode(event);
        if (decoded is Map) {
          yield Map<String, dynamic>.from(decoded);
        }
      }
    }
  } finally {
    pingTimer.cancel();
    await socket.close();
  }
}
