import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/constants/routes.dart';
import '../../../shared/extensions/money_extensions.dart';
import '../../events/providers/event_provider.dart';
import '../../products/providers/product_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/cart_sheet.dart';
import '../widgets/product_grid.dart';

class CashRegisterPage extends StatefulWidget {
  const CashRegisterPage({super.key});

  @override
  State<CashRegisterPage> createState() => _CashRegisterPageState();
}

class _CashRegisterPageState extends State<CashRegisterPage> {
  Future<void> _openCartModal(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) {
        return const FractionallySizedBox(
          heightFactor: 0.92,
          child: CartSheet(),
        );
      },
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
        title: const Text(
          'Orderflow Kasse',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Bestellungen',
            onPressed: () => Navigator.pushNamed(context, Routes.orders),
            icon: const Icon(Icons.receipt_long_outlined),
          ),
          IconButton(
            tooltip: 'Bar verbinden',
            onPressed: () => Navigator.pushNamed(context, Routes.hostAccess),
            icon: const Icon(Icons.qr_code_2_outlined),
          ),
          IconButton(
            tooltip: 'Warenkorb',
            onPressed: () => _openCartModal(context),
            icon: const Icon(Icons.shopping_cart_outlined),
          ),
          IconButton(
            tooltip: 'Events',
            onPressed: () => Navigator.pushNamed(context, Routes.events),
            icon: const Icon(Icons.event_outlined),
          ),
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
      body: Consumer3<ProductProvider, CartProvider, EventProvider>(
        builder: (context, productProvider, cart, events, _) {
          final theme = Theme.of(context);
          final scheme = theme.colorScheme;
          final activeEvent = events.currentEvent;
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (activeEvent != null) ...[
                  Text(
                    activeEvent.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_dateLabel(activeEvent.startDate)} bis ${_dateLabel(activeEvent.endDate)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Material(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(24),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => _openCartModal(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: scheme.secondary,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Icon(
                              Icons.shopping_cart_checkout_outlined,
                              color: scheme.onSecondary,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Warenkorb',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: scheme.onSecondaryContainer,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  cart.itemCount == 0
                                      ? 'Antippen zum Oeffnen'
                                      : '${cart.itemCount} Artikel • ${cart.totalCents.toCurrency()}',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: scheme.onSecondaryContainer
                                        .withAlpha(220),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: scheme.onSecondaryContainer,
                            size: 34,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ProductGrid(
                    products: productProvider.products,
                    onSelected: cart.addProduct,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

String _dateLabel(DateTime value) {
  final day = value.day.toString().padLeft(2, '0');
  final month = value.month.toString().padLeft(2, '0');
  return '$day.$month.${value.year}';
}
