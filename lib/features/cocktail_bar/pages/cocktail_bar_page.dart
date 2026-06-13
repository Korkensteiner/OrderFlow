import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/enums/order_status.dart';
import '../../orders/providers/order_provider.dart';
import '../widgets/order_status_column.dart';

class CocktailBarPage extends StatelessWidget {
  const CocktailBarPage({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Bar')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final status in OrderStatus.values) ...[
              OrderStatusColumn(
                status: status,
                orders: orders.byStatus(status),
              ),
              if (status != OrderStatus.values.last) const SizedBox(width: 12),
            ],
          ],
        ),
      ),
    );
  }
}
