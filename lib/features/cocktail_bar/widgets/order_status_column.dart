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
    this.expanded = true,
  });

  final OrderStatus status;
  final List<Order> orders;
  final void Function(Order order, OrderStatus status) onStatusChanged;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          status.label,
          style: Theme.of(context).textTheme.titleMedium,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 12),
        if (expanded)
          Expanded(
            child: _OrderList(
              orders: orders,
              onStatusChanged: onStatusChanged,
            ),
          )
        else
          _OrderList(
            orders: orders,
            onStatusChanged: onStatusChanged,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
          ),
      ],
    );

    return expanded ? Expanded(child: content) : content;
  }
}

class _OrderList extends StatelessWidget {
  const _OrderList({
    required this.orders,
    required this.onStatusChanged,
    this.shrinkWrap = false,
    this.physics,
  });

  final List<Order> orders;
  final void Function(Order order, OrderStatus status) onStatusChanged;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return const Text('Keine Auftraege.');
    }

    return ListView.separated(
      shrinkWrap: shrinkWrap,
      physics: physics,
      itemCount: orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final order = orders[index];
        return BarOrderCard(
          order: order,
          onStatusChanged: (status) => onStatusChanged(order, status),
        );
      },
    );
  }
}
