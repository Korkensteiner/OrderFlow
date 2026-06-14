class WebsocketEvent {
  const WebsocketEvent({required this.type, required this.payload});

  final String type;
  final Map<String, Object?> payload;

  factory WebsocketEvent.fromJson(Map<String, Object?> json) {
    return WebsocketEvent(
      type: json['type'] as String,
      payload: Map<String, Object?>.from(json['payload'] as Map),
    );
  }

  Map<String, Object?> toJson() {
    return {'type': type, 'payload': payload};
  }
}
