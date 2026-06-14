import 'dart:convert';
import 'dart:io';

import '../../shared/dto/websocket_event.dart';

class WebsocketServer {
  final _clients = <WebSocket>{};

  int get clientCount => _clients.length;

  Future<void> add(HttpRequest request) async {
    final socket = await WebSocketTransformer.upgrade(request);
    _clients.add(socket);
    socket.done.whenComplete(() {
      _clients.remove(socket);
    });
  }

  void broadcast(WebsocketEvent event) {
    final encoded = jsonEncode(event.toJson());
    for (final client in List<WebSocket>.from(_clients)) {
      if (client.readyState == WebSocket.open) {
        client.add(encoded);
      } else {
        _clients.remove(client);
      }
    }
  }

  Future<void> close() async {
    for (final client in List<WebSocket>.from(_clients)) {
      await client.close();
    }
    _clients.clear();
  }
}
