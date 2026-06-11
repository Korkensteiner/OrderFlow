import '../models/order_item.dart';

class CreateOrderRequest {
  const CreateOrderRequest({required this.items, required this.paidCents});

  final List<OrderItem> items;
  final int paidCents;
}
