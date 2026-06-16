import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/extensions/money_extensions.dart';
import '../../../shared/models/cash_payment.dart';
import '../../../shared/models/order_item.dart';
import '../../../shared/widgets/app_card.dart';
import '../../orders/providers/order_provider.dart';
import '../providers/cart_provider.dart';
import 'payment_panel.dart';

class CartSheet extends StatelessWidget {
  const CartSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Consumer<CartProvider>(
        builder: (context, cart, _) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: cart.items.isEmpty
                ? const _EmptyCartState()
                : Column(
                    children: [
                      Container(
                        width: 52,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final wide = constraints.maxWidth >= 960;
                            final itemsPanel = _CartItemsPanel(items: cart.items);
                            final paymentPanel = PaymentPanel(
                              totalCents: cart.totalCents,
                              canCheckout: cart.items.isNotEmpty,
                              onCheckout: (payment) {
                                _checkout(context, payment);
                              },
                            );

                            if (wide) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 3, child: itemsPanel),
                                  const SizedBox(width: 16),
                                  Expanded(flex: 2, child: paymentPanel),
                                ],
                              );
                            }

                            return ListView(
                              children: [
                                itemsPanel,
                                const SizedBox(height: 16),
                                paymentPanel,
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }

  Future<void> _checkout(BuildContext context, CashPayment payment) async {
    final cart = context.read<CartProvider>();
    final orderProvider = context.read<OrderProvider>();
    final order = await orderProvider.create(
      cart.items,
      paidCents: payment.receivedCents,
      changeCents: payment.changeCents,
    );
    cart.clear();
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Auftrag ${order.dailyNumber} wurde erfasst.')),
    );
    Navigator.of(context).pop();
  }
}

class _EmptyCartState extends StatelessWidget {
  const _EmptyCartState();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.shopping_cart_outlined, size: 56),
        const SizedBox(height: 12),
        Text(
          'Dein Warenkorb ist aktuell leer.',
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Waehle Produkte aus und oeffne den Warenkorb jederzeit erneut.',
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _CartItemsPanel extends StatelessWidget {
  const _CartItemsPanel({required this.items});

  final List<OrderItem> items;

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Artikel im Warenkorb',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          for (final item in items) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.product.name,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${item.product.priceCents.toCurrency()} pro Stk.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Gesamt: ${item.totalCents.toCurrency()}',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton.outlined(
                            tooltip: 'Menge verringern',
                            onPressed: () {
                              cart.decrementQuantity(item.product.id);
                            },
                            icon: const Icon(Icons.remove),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              '${item.quantity}',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          IconButton.filledTonal(
                            tooltip: 'Menge erhoehen',
                            onPressed: () {
                              cart.incrementQuantity(item.product.id);
                            },
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () {
                          cart.removeProduct(item.product.id);
                        },
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Entfernen'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
