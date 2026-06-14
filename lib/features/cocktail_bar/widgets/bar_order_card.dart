import 'package:flutter/material.dart';

import '../../../shared/enums/order_status.dart';
import '../../../shared/extensions/datetime_extensions.dart';
import '../../../shared/extensions/money_extensions.dart';
import '../../../shared/models/order.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/status_chip.dart';

class BarOrderCard extends StatelessWidget {
  const BarOrderCard({
    super.key,
    required this.order,
    required this.onStatusChanged,
  });

  final Order order;
  final ValueChanged<OrderStatus> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Auftrag ${order.dailyNumber}')),
              StatusChip(status: order.status),
            ],
          ),
          const SizedBox(height: 8),
          for (final item in order.items)
            Text('${item.quantity}x ${item.product.name}'),
          const SizedBox(height: 8),
          Text(
            '${order.totalCents.toCurrency()} - ${order.createdAt.toDisplayDate()}',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (order.status == OrderStatus.newIn)
                Expanded(
                  child: FilledButton(
                    onPressed: () => onStatusChanged(OrderStatus.inWork),
                    child: const Text('In Arbeit'),
                  ),
                ),
              if (order.status == OrderStatus.inWork ||
                  order.status == OrderStatus.later) ...[
                Expanded(
                  child: FilledButton(
                    onPressed: () => onStatusChanged(OrderStatus.finished),
                    child: const Text('Fertig'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
