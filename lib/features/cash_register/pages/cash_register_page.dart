import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/services/device_info_service.dart';
import '../../../core/server/local_server.dart';
import '../../../shared/constants/routes.dart';
import '../../orders/providers/order_provider.dart';
import '../../products/providers/product_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/cart_summary.dart';
import '../widgets/payment_panel.dart';
import '../widgets/product_grid.dart';

class CashRegisterPage extends StatelessWidget {
  const CashRegisterPage({super.key});

  static const _deviceInfoService = DeviceInfoService();

  Future<void> _checkout(BuildContext context) async {
    final cart = context.read<CartProvider>();
    final orderProvider = context.read<OrderProvider>();
    final order = await orderProvider.create(cart.items, cart.totalCents);
    cart.clear();
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Auftrag ${order.dailyNumber} wurde erfasst.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Zurueck',
          onPressed: () {
            Navigator.pushReplacementNamed(context, Routes.roleSelection);
          },
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Orderflow Kasse'),
        actions: [
          IconButton(
            tooltip: 'Produkte',
            onPressed: () => Navigator.pushNamed(context, Routes.products),
            icon: const Icon(Icons.inventory_2_outlined),
          ),
          IconButton(
            tooltip: 'Umsatz',
            onPressed: () => Navigator.pushNamed(context, Routes.revenue),
            icon: const Icon(Icons.query_stats_outlined),
          ),
          IconButton(
            tooltip: 'Einstellungen',
            onPressed: () => Navigator.pushNamed(context, Routes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;

          return FutureBuilder<String>(
            future: _deviceInfoService.localIpAddress(),
            builder: (context, snapshot) {
              final hostAddress =
                  'http://${snapshot.data ?? '...'}:${LocalServer().port}';

              return Consumer2<ProductProvider, CartProvider>(
                builder: (context, productProvider, cart, _) {
                  final content = [
                    Expanded(
                      child: ProductGrid(
                        products: productProvider.products,
                        onSelected: cart.addProduct,
                      ),
                    ),
                    const SizedBox(width: 16, height: 16),
                    SizedBox(
                      width: wide ? 320 : double.infinity,
                      child: Column(
                        children: [
                          CartSummary(
                            items: cart.items,
                            totalCents: cart.totalCents,
                          ),
                          const SizedBox(height: 16),
                          PaymentPanel(
                            totalCents: cart.totalCents,
                            canCheckout: cart.items.isNotEmpty,
                            onCheckout: () {
                              _checkout(context);
                            },
                          ),
                        ],
                      ),
                    ),
                  ];

                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text('Host erreichbar unter $hostAddress'),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: wide
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: content,
                                )
                              : Column(children: content),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
