import 'package:flutter/material.dart';

import '../../../shared/enums/order_status.dart';
import '../../../shared/models/order.dart';
import 'bar_order_card.dart';

class OrderStatusColumn extends StatelessWidget {
  const OrderStatusColumn({
    super.key,
    required this.status,
    required this.orders,
    required this.onStatusChanged,
  });

  final OrderStatus status;
  final List<Order> orders;
  final void Function(Order order, OrderStatus status) onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(status.label, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final order = orders[index];
                return BarOrderCard(
                  order: order,
                  onStatusChanged: (status) => onStatusChanged(order, status),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
