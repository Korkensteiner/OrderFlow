import '../enums/order_status.dart';
import 'order_item.dart';

class Order {
  const Order({
    required this.id,
    required this.eventId,
    required this.dailyNumber,
    required this.createdAt,
    required this.items,
    this.status = OrderStatus.newIn,
    this.paidCents = 0,
    this.changeCents = 0,
    this.tipCents = 0,
  });

  final String id;
  final String eventId;
  final int dailyNumber;
  final DateTime createdAt;
  final List<OrderItem> items;
  final OrderStatus status;
  final int paidCents;
  final int changeCents;
  final int tipCents;

  int get totalCents => items.fold(0, (sum, item) => sum + item.totalCents);

  factory Order.fromJson(Map<String, Object?> json) {
    final rawItems = json['items'] as List;
    return Order(
      id: json['id'] as String,
      eventId: json['eventId'] as String? ?? 'legacy-default',
      dailyNumber: json['dailyNumber'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      items: rawItems
          .map(
            (item) => OrderItem.fromJson(
              Map<String, Object?>.from(item as Map),
            ),
          )
          .toList(growable: false),
      status: OrderStatus.values.byName(json['status'] as String),
      paidCents: json['paidCents'] as int? ?? 0,
      changeCents: json['changeCents'] as int? ?? 0,
      tipCents: json['tipCents'] as int? ?? 0,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'eventId': eventId,
      'dailyNumber': dailyNumber,
      'createdAt': createdAt.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(growable: false),
      'status': status.name,
      'paidCents': paidCents,
      'changeCents': changeCents,
      'tipCents': tipCents,
      'totalCents': totalCents,
    };
  }

  Order copyWith({
    String? eventId,
    int? dailyNumber,
    List<OrderItem>? items,
    OrderStatus? status,
    int? paidCents,
    int? changeCents,
    int? tipCents,
  }) {
    return Order(
      id: id,
      eventId: eventId ?? this.eventId,
      dailyNumber: dailyNumber ?? this.dailyNumber,
      createdAt: createdAt,
      items: items ?? this.items,
      status: status ?? this.status,
      paidCents: paidCents ?? this.paidCents,
      changeCents: changeCents ?? this.changeCents,
      tipCents: tipCents ?? this.tipCents,
    );
  }
}
