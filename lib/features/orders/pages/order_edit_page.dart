import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/enums/order_status.dart';
import '../../../shared/extensions/datetime_extensions.dart';
import '../../../shared/extensions/money_extensions.dart';
import '../../../shared/models/cash_payment.dart';
import '../../../shared/models/order.dart';
import '../../../shared/models/order_item.dart';
import '../../../shared/models/product.dart';
import '../../../shared/widgets/price_text.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../products/providers/product_provider.dart';
import '../providers/order_provider.dart';

class OrderEditPage extends StatefulWidget {
  const OrderEditPage({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderEditPage> createState() => _OrderEditPageState();
}

class _OrderEditPageState extends State<OrderEditPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _receivedController;
  late TextEditingController _finalPaidController;
  late OrderStatus _status;
  late List<OrderItem> _items;
  bool _isSaving = false;

  Order get _order =>
      context.read<OrderProvider>().orders.singleWhere((o) => o.id == widget.orderId);

  @override
  void initState() {
    super.initState();
    final order = _order;
    _status = order.status;
    _items = order.items.map((item) => item.copyWith()).toList(growable: true);
    _receivedController = TextEditingController(
      text: _format(order.paidCents),
    );
    _finalPaidController = TextEditingController(
      text: _format(order.paidCents - order.changeCents),
    );
  }

  @override
  void dispose() {
    _receivedController.dispose();
    _finalPaidController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    final payment = _payment;

    return Scaffold(
      appBar: AppBar(title: Text('Bestellung #${order.dailyNumber}')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(order.createdAt.toDisplayDate()),
            const SizedBox(height: 8),
            StatusChip(status: _status),
            const SizedBox(height: 16),
            DropdownButtonFormField<OrderStatus>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: [
                for (final status in OrderStatus.values)
                  DropdownMenuItem(value: status, child: Text(status.label)),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _status = value;
                });
              },
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Positionen',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton.icon(
                  onPressed: _addProduct,
                  icon: const Icon(Icons.add),
                  label: const Text('Produkt'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_items.isEmpty)
              const Text('Mindestens eine Position ist erforderlich.')
            else
              ..._items.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.product.name),
                              const SizedBox(height: 4),
                              Text(
                                '${item.product.priceCents.toCurrency()} x ${item.quantity}',
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => _changeQuantity(index, -1),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text('${item.quantity}'),
                        IconButton(
                          onPressed: () => _changeQuantity(index, 1),
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                        IconButton(
                          onPressed: () => _removeItem(index),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 8),
            PriceText(_totalCents),
            const SizedBox(height: 16),
            TextFormField(
              controller: _receivedController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Bekommen in EUR'),
              onChanged: (_) => setState(() {}),
              validator: (_) => _items.isEmpty ? 'Bitte Positionen erfassen.' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _finalPaidController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Gast gibt final in EUR'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Text('Retour: ${payment.changeCents.toCurrency()}'),
            const SizedBox(height: 4),
            Text('Trinkgeld: ${payment.tipCents.toCurrency()}'),
            if (!payment.isValid) ...[
              const SizedBox(height: 8),
              Text(
                payment.finalPaidCents < _totalCents
                    ? 'Finalbetrag ist kleiner als der zu zahlende Betrag.'
                    : 'Finalbetrag ist groesser als bekommen.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: Text(_isSaving ? 'Speichert...' : 'Speichern'),
            ),
          ],
        ),
      ),
    );
  }

  int get _totalCents => _items.fold<int>(0, (sum, item) => sum + item.totalCents);

  CashPayment get _payment => CashPayment(
    totalCents: _totalCents,
    receivedCents: _parseCents(_receivedController.text),
    finalPaidCents: _parseCents(_finalPaidController.text),
  );

  Future<void> _addProduct() async {
    final products = context.read<ProductProvider>().products;
    if (products.isEmpty) {
      await context.read<ProductProvider>().loadProducts();
    }
    if (!mounted) {
      return;
    }

    final selected = await showModalBottomSheet<Product>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final availableProducts = context.read<ProductProvider>().products;
        return ListView.builder(
          itemCount: availableProducts.length,
          itemBuilder: (context, index) {
            final product = availableProducts[index];
            return ListTile(
              title: Text(product.name),
              subtitle: Text(product.category.label),
              trailing: Text(product.priceCents.toCurrency()),
              onTap: () => Navigator.of(context).pop(product),
            );
          },
        );
      },
    );

    if (selected == null) {
      return;
    }

    setState(() {
      final index = _items.indexWhere((item) => item.product.id == selected.id);
      if (index == -1) {
        _items.add(OrderItem(product: selected));
      } else {
        _items[index] = _items[index].copyWith(
          quantity: _items[index].quantity + 1,
        );
      }
    });
  }

  void _changeQuantity(int index, int delta) {
    setState(() {
      final current = _items[index];
      final nextQuantity = current.quantity + delta;
      if (nextQuantity <= 0) {
        _items.removeAt(index);
        return;
      }
      _items[index] = current.copyWith(quantity: nextQuantity);
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_items.isEmpty || !_payment.isValid) {
      setState(() {});
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final order = _order.copyWith(
        items: List.unmodifiable(_items),
        status: _status,
        paidCents: _payment.receivedCents,
        changeCents: _payment.changeCents,
        tipCents: _payment.tipCents,
      );
      await context.read<OrderProvider>().saveOrder(order);

      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  int _parseCents(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      return 0;
    }
    final amount = double.tryParse(normalized);
    if (amount == null || amount < 0) {
      return 0;
    }
    return (amount * 100).round();
  }

  String _format(int cents) {
    return (cents / 100).toStringAsFixed(2);
  }
}
