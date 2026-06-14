import 'package:flutter/material.dart';

import '../../../shared/extensions/money_extensions.dart';
import '../../../shared/models/order_item.dart';
import '../../../shared/widgets/app_card.dart';

class CartSummary extends StatelessWidget {
  const CartSummary({super.key, required this.items, required this.totalCents});

  final List<OrderItem> items;
  final int totalCents;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Warenkorb',
            style: Theme.of(context).textTheme.titleLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          if (items.isEmpty) const Text('Noch keine Produkte gewaehlt.'),
          for (final item in items)
            Text(
              '${item.quantity}x ${item.product.name} - ${item.totalCents.toCurrency()}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          const Divider(),
          Text(
            'Summe: ${totalCents.toCurrency()}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
