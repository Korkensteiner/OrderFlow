import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/enums/order_status.dart';
import '../../../shared/extensions/datetime_extensions.dart';
import '../../../shared/extensions/money_extensions.dart';
import '../../../shared/models/cash_payment.dart';
import '../../../shared/models/order.dart';
import '../../../shared/models/order_item.dart';
import '../../../shared/models/product.dart';
import '../../../shared/widgets/app_card.dart';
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final previousFinalPaidCents = order.paidCents - order.changeCents;
    final settledOrderAmountCents = previousFinalPaidCents > order.totalCents
        ? order.totalCents
        : previousFinalPaidCents;
    final totalDeltaCents = _totalCents - order.totalCents;
    final remainingDueCents = _totalCents - settledOrderAmountCents;
    final refundSuggestionCents = settledOrderAmountCents - _totalCents;
    final financialHeadline = remainingDueCents > 0
        ? 'Noch offen: ${remainingDueCents.toCurrency()}'
        : refundSuggestionCents > 0
        ? 'Zu viel kassiert: ${refundSuggestionCents.toCurrency()}'
        : 'Zahlung passt genau';
    final financialColor = remainingDueCents > 0
        ? scheme.errorContainer
        : refundSuggestionCents > 0
        ? scheme.primaryContainer
        : scheme.tertiaryContainer;
    final financialForeground = remainingDueCents > 0
        ? scheme.onErrorContainer
        : refundSuggestionCents > 0
        ? scheme.onPrimaryContainer
        : scheme.onTertiaryContainer;

    return Scaffold(
      appBar: AppBar(title: Text('Bestellung #${order.dailyNumber}')),
      body: Form(
        key: _formKey,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 1000;
            final leftColumn = [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Preisuebersicht',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                order.createdAt.toDisplayDate(),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        StatusChip(status: _status),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: financialColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Finanzieller Status',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: financialForeground.withAlpha(220),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            financialHeadline,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: financialForeground,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            remainingDueCents > 0
                                ? 'Die alte Zahlung reicht fuer die geaenderte Bestellung noch nicht aus.'
                                : refundSuggestionCents > 0
                                ? 'Nach dem Aendern wurde mehr fuer die Rechnung verbucht als noetig.'
                                : 'Die bestehende Zahlung passt weiterhin zum neuen Rechnungsbetrag.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: financialForeground.withAlpha(220),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: wide ? 2 : 1,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: wide ? 2.7 : 3.4,
                      children: [
                        _MetricCard(
                          label: 'Alter Betrag',
                          value: order.totalCents.toCurrency(),
                        ),
                        _MetricCard(
                          label: 'Neuer Betrag',
                          value: _totalCents.toCurrency(),
                          emphasize: true,
                        ),
                        _MetricCard(
                          label: 'Differenz',
                          value:
                              '${totalDeltaCents >= 0 ? '+' : '-'}${totalDeltaCents.abs().toCurrency()}',
                          tint: totalDeltaCents >= 0
                              ? scheme.errorContainer
                              : scheme.primaryContainer,
                        ),
                        _MetricCard(
                          label: 'Bereits fuer Rechnung verbucht',
                          value: settledOrderAmountCents.toCurrency(),
                        ),
                      ],
                    ),
                    if (order.tipCents > 0) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Bereits erfasstes Trinkgeld: ${order.tipCents.toCurrency()}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Zahlung anpassen',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<OrderStatus>(
                      initialValue: _status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: [
                        for (final status in OrderStatus.values)
                          DropdownMenuItem(
                            value: status,
                            child: Text(status.label),
                          ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          _status = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _receivedController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Erhaltenes Bargeld in EUR',
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (_) =>
                          _items.isEmpty ? 'Bitte Positionen erfassen.' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _finalPaidController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Fuer diese Bestellung einbehalten in EUR',
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Nach der Aenderung sollten mindestens ${_totalCents.toCurrency()} fuer diese Bestellung einbehalten sein.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _MetricCard(
                            label: 'Rueckgeld',
                            value: payment.changeCents.toCurrency(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _MetricCard(
                            label: 'Trinkgeld',
                            value: payment.tipCents.toCurrency(),
                            tint: payment.tipCents > 0
                                ? scheme.tertiaryContainer
                                : null,
                          ),
                        ),
                      ],
                    ),
                    if (!payment.isValid) ...[
                      const SizedBox(height: 12),
                      Text(
                        payment.finalPaidCents < _totalCents
                            ? 'Der einbehaltene Betrag ist noch kleiner als der neue Rechnungsbetrag.'
                            : 'Der einbehaltene Betrag ist groesser als das erhaltene Bargeld.',
                        style: TextStyle(
                          color: scheme.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: _isSaving ? null : _save,
                      child: Text(_isSaving ? 'Speichert...' : 'Speichern'),
                    ),
                  ],
                ),
              ),
            ];
            final rightColumn = AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Positionen',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _addProduct,
                        icon: const Icon(Icons.add),
                        label: const Text('Produkt'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  PriceText(_totalCents),
                  const SizedBox(height: 16),
                  if (_items.isEmpty)
                    const Text('Mindestens eine Position ist erforderlich.')
                  else
                    ..._items.asMap().entries.map((entry) {
                      final index = entry.key;
                      final item = entry.value;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLowest,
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
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.product.category.label,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${item.product.priceCents.toCurrency()} x ${item.quantity}',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  item.totalCents.toCurrency(),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton.outlined(
                                      onPressed: () =>
                                          _changeQuantity(index, -1),
                                      icon: const Icon(
                                        Icons.remove_circle_outline,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      child: Text(
                                        '${item.quantity}',
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                    ),
                                    IconButton.filledTonal(
                                      onPressed: () => _changeQuantity(index, 1),
                                      icon: const Icon(
                                        Icons.add_circle_outline,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => _removeItem(index),
                                      icon: const Icon(Icons.delete_outline),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            );

            return Padding(
              padding: const EdgeInsets.all(16),
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: ListView(children: leftColumn),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 4,
                          child: ListView(children: [rightColumn]),
                        ),
                      ],
                    )
                  : ListView(
                      children: [
                        ...leftColumn,
                        rightColumn,
                      ],
                    ),
            );
          },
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

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: emphasize ? theme.colorScheme.primary : null,
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    this.emphasize = false,
    this.tint,
  });

  final String label;
  final String value;
  final bool emphasize;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final background = tint ?? scheme.surfaceContainerHighest;
    final foreground = ThemeData.estimateBrightnessForColor(background) ==
            Brightness.dark
        ? Colors.white
        : scheme.onSurface;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: foreground.withAlpha(210),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
              color: emphasize ? scheme.primary : foreground,
            ),
          ),
        ],
      ),
    );
  }
}
