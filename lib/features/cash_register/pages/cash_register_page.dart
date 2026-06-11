import 'package:flutter/material.dart';

import '../../../shared/constants/routes.dart';
import '../../../shared/models/order_item.dart';
import '../../../shared/models/product.dart';
import '../../orders/repositories/order_repository.dart';
import '../../products/repositories/product_repository.dart';
import '../widgets/cart_summary.dart';
import '../widgets/payment_panel.dart';
import '../widgets/product_grid.dart';

class CashRegisterPage extends StatefulWidget {
  const CashRegisterPage({super.key});

  @override
  State<CashRegisterPage> createState() => _CashRegisterPageState();
}

class _CashRegisterPageState extends State<CashRegisterPage> {
  final _repository = ProductRepository();
  final _orderRepository = OrderRepository();
  final List<OrderItem> _items = [];
  List<Product> _products = const [];

  int get _totalCents => _items.fold(0, (sum, item) => sum + item.totalCents);

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final products = await _repository.loadProducts();
    if (mounted) {
      setState(() => _products = products);
    }
  }

  void _addProduct(Product product) {
    setState(() {
      final index = _items.indexWhere((item) => item.product.id == product.id);
      if (index == -1) {
        _items.add(OrderItem(product: product));
      } else {
        _items[index] = _items[index].copyWith(
          quantity: _items[index].quantity + 1,
        );
      }
    });
  }

  Future<void> _checkout() async {
    final items = List<OrderItem>.unmodifiable(_items);
    final paidCents = _totalCents;
    await _orderRepository.createOrder(items: items, paidCents: paidCents);
    if (!mounted) {
      return;
    }
    setState(_items.clear);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Auftrag wurde erfasst.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orderflow Kasse'),
        actions: [
          IconButton(
            tooltip: 'Bar',
            onPressed: () => Navigator.pushNamed(context, Routes.cocktailBar),
            icon: const Icon(Icons.local_bar_outlined),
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          final content = [
            Expanded(
              child: ProductGrid(products: _products, onSelected: _addProduct),
            ),
            const SizedBox(width: 16, height: 16),
            SizedBox(
              width: wide ? 320 : double.infinity,
              child: Column(
                children: [
                  CartSummary(items: _items, totalCents: _totalCents),
                  const SizedBox(height: 16),
                  PaymentPanel(
                    totalCents: _totalCents,
                    canCheckout: _items.isNotEmpty,
                    onCheckout: () {
                      _checkout();
                    },
                  ),
                ],
              ),
            ),
          ];
          return Padding(
            padding: const EdgeInsets.all(16),
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: content,
                  )
                : Column(children: content),
          );
        },
      ),
    );
  }
}
