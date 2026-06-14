import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../shared/dto/websocket_event.dart';

class WebsocketClient {
  WebSocket? _socket;
  final _controller = StreamController<WebsocketEvent>.broadcast();

  Stream<WebsocketEvent> get events => _controller.stream;

  Future<void> connect(String url, {required String accessToken}) async {
    await close();
    _socket = await WebSocket.connect(
      url,
      headers: {'x-orderflow-token': accessToken},
    );
    _socket!.listen(
      (message) {
        final decoded = Map<String, Object?>.from(
          jsonDecode(message as String) as Map,
        );
        _controller.add(WebsocketEvent.fromJson(decoded));
      },
      onError: _controller.addError,
      onDone: () {
        _socket = null;
      },
    );
  }

  Future<void> close() async {
    await _socket?.close();
    _socket = null;
  }

  Future<void> dispose() async {
    await close();
    await _controller.close();
  }
}
