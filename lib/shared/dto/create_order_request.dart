import '../models/order_item.dart';

class CreateOrderRequest {
  const CreateOrderRequest({
    required this.items,
    required this.paidCents,
    this.changeCents = 0,
  });

  final List<OrderItem> items;
  final int paidCents;
  final int changeCents;

  factory CreateOrderRequest.fromJson(Map<String, Object?> json) {
    final rawItems = json['items'] as List;
    return CreateOrderRequest(
      items: rawItems
          .map(
            (item) => OrderItem.fromJson(
              Map<String, Object?>.from(item as Map),
            ),
          )
          .toList(growable: false),
      paidCents: json['paidCents'] as int,
      changeCents: json['changeCents'] as int? ?? 0,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'items': items.map((item) => item.toJson()).toList(growable: false),
      'paidCents': paidCents,
      'changeCents': changeCents,
    };
  }
}
