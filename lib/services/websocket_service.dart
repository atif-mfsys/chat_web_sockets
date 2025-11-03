import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketService {
  final String url;
  WebSocketChannel? _channel;
  StreamController<Map<String, dynamic>> incomingController =
      StreamController.broadcast();

  WebSocketService(this.url);

  void connect() {
    try {
      print("🔌 Connecting to WebSocket: $url");
      _channel = WebSocketChannel.connect(Uri.parse(url));

      _channel!.stream.listen((event) {
        if (event is! String || event.trim().isEmpty) return;
        print("📩 Event: $event");

        try {
          Map<String, dynamic> decoded = jsonDecode(event);
          if (decoded is Map && decoded.containsKey('payload')) {
            incomingController
                .add(Map<String, dynamic>.from(decoded['payload']));
          } else if (decoded is Map && decoded.containsKey('content')) {
            incomingController.add(decoded);
          }
        } catch (_) {
          incomingController.add({
            'id': DateTime.now().toIso8601String(),
            'content': event.toString(),
            'type': 'text',
            'isSender': false,
            'timestamp': DateTime.now().toIso8601String(),
          });
        }
      });
    } catch (e) {
      print("❌ Failed to connect: $e");
    }
  }

  void sendJson(Map<String, dynamic> json) {
    if (_channel == null) connect();
    try {
      _channel?.sink.add(jsonEncode(json));
      print("📤 Sent: $json");
    } catch (e) {
      print("❌ Send error: $e");
    }
  }

  void dispose() {
    _channel?.sink.close();
    incomingController.close();
  }
}