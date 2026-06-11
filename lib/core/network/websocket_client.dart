import '../../shared/dto/websocket_event.dart';

class WebsocketClient {
  final _events = <WebsocketEvent>[];

  Stream<WebsocketEvent> get events => Stream.fromIterable(_events);

  void addMockEvent(WebsocketEvent event) {
    _events.add(event);
  }
}
