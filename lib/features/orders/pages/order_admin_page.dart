import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/constants/routes.dart';
import '../../../shared/extensions/datetime_extensions.dart';
import '../../../shared/extensions/money_extensions.dart';
import '../../../shared/widgets/status_chip.dart';
import '../providers/order_provider.dart';
import 'order_edit_page.dart';

class OrderAdminPage extends StatefulWidget {
  const OrderAdminPage({super.key});

  @override
  State<OrderAdminPage> createState() => _OrderAdminPageState();
}

class _OrderAdminPageState extends State<OrderAdminPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final orders = context.read<OrderProvider>();
      if (orders.orders.isEmpty) {
        orders.load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Zurueck',
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
              return;
            }
            Navigator.pushReplacementNamed(context, Routes.roleSelection);
          },
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Bestellungen'),
      ),
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, _) {
          final orders = orderProvider.orders;
          if (orders.isEmpty) {
            return const Center(child: Text('Noch keine Bestellungen vorhanden.'));
          }

          return RefreshIndicator(
            onRefresh: orderProvider.load,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final order = orders[index];
                final itemCount = order.items.fold<int>(
                  0,
                  (sum, item) => sum + item.quantity,
                );

                return Card(
                  child: ListTile(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => OrderEditPage(orderId: order.id),
                      ),
                    ),
                    title: Text(
                      'Bestellung #${order.dailyNumber}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 6),
                        Text(order.createdAt.toDisplayDate()),
                        const SizedBox(height: 6),
                        Text('$itemCount Positionen • ${order.totalCents.toCurrency()}'),
                        const SizedBox(height: 6),
                        StatusChip(status: order.status),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
