import '../enums/order_status.dart';
import 'order_item.dart';

class Order {
  const Order({
    required this.id,
    required this.createdAt,
    required this.items,
    this.status = OrderStatus.newIn,
    this.paidCents = 0,
    this.tipCents = 0,
  });

  final String id;
  final DateTime createdAt;
  final List<OrderItem> items;
  final OrderStatus status;
  final int paidCents;
  final int tipCents;

  int get totalCents => items.fold(0, (sum, item) => sum + item.totalCents);
  int get changeCents {
    final change = paidCents - totalCents;
    return change < 0 ? 0 : change;
  }

  Order copyWith({
    List<OrderItem>? items,
    OrderStatus? status,
    int? paidCents,
    int? tipCents,
  }) {
    return Order(
      id: id,
      createdAt: createdAt,
      items: items ?? this.items,
      status: status ?? this.status,
      paidCents: paidCents ?? this.paidCents,
      tipCents: tipCents ?? this.tipCents,
    );
  }
}
