import 'package:flutter/material.dart';

import '../../../shared/extensions/datetime_extensions.dart';
import '../../../shared/extensions/money_extensions.dart';
import '../../../shared/models/order.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/status_chip.dart';

class BarOrderCard extends StatelessWidget {
  const BarOrderCard({super.key, required this.order});

  final Order order;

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
        ],
      ),
    );
  }
}
