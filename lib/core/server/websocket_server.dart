import '../../shared/dto/websocket_event.dart';

class WebsocketServer {
  final _events = <WebsocketEvent>[];

  List<WebsocketEvent> get sentEvents => List.unmodifiable(_events);

  void broadcast(WebsocketEvent event) {
    _events.add(event);
  }
}
