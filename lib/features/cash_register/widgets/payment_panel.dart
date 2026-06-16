import 'package:flutter/material.dart';

import '../../../shared/extensions/money_extensions.dart';
import '../../../shared/models/cash_payment.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';

class PaymentPanel extends StatefulWidget {
  const PaymentPanel({
    super.key,
    required this.totalCents,
    required this.onCheckout,
    required this.canCheckout,
  });

  final int totalCents;
  final ValueChanged<CashPayment> onCheckout;
  final bool canCheckout;

  @override
  State<PaymentPanel> createState() => _PaymentPanelState();
}

class _PaymentPanelState extends State<PaymentPanel> {
  static const List<int> _commonCashValues = [500, 1000, 2000, 5000, 10000];

  late final TextEditingController _receivedController;
  late final TextEditingController _finalPaidController;

  @override
  void initState() {
    super.initState();
    _receivedController = TextEditingController(
      text: widget.totalCents == 0 ? '' : _format(widget.totalCents),
    )..addListener(_onChanged);
    _finalPaidController = TextEditingController(
      text: widget.totalCents == 0 ? '' : _format(widget.totalCents),
    )..addListener(_onChanged);
  }

  @override
  void didUpdateWidget(covariant PaymentPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.totalCents == oldWidget.totalCents) {
      return;
    }
    if (_receivedController.text.trim().isEmpty ||
        _parseCents(_receivedController.text) == oldWidget.totalCents) {
      _receivedController.text =
          widget.totalCents == 0 ? '' : _format(widget.totalCents);
    }
    if (_finalPaidController.text.trim().isEmpty ||
        _parseCents(_finalPaidController.text) == oldWidget.totalCents) {
      _finalPaidController.text =
          widget.totalCents == 0 ? '' : _format(widget.totalCents);
    }
  }

  @override
  void dispose() {
    _receivedController
      ..removeListener(_onChanged)
      ..dispose();
    _finalPaidController
      ..removeListener(_onChanged)
      ..dispose();
    super.dispose();
  }

  CashPayment get _payment => CashPayment(
    totalCents: widget.totalCents,
    receivedCents: _parseCents(_receivedController.text),
    finalPaidCents: _parseCents(_finalPaidController.text),
  );

  @override
  Widget build(BuildContext context) {
    final payment = _payment;
    final isValid = widget.canCheckout && payment.isValid;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Zahlung',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Offener Betrag',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimaryContainer.withAlpha(220),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.totalCents.toCurrency(),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Bargeld vom Gast',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Wie viel Geld wurde uebergeben?',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _receivedController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            decoration: const InputDecoration(
              labelText: 'Erhalten',
              hintText: 'z. B. 20,00',
              prefixText: 'EUR ',
            ),
          ),
          const SizedBox(height: 10),
          _ActionChipGroup(
            children: [
              for (final amount in _receivedSuggestions)
                OutlinedButton(
                  onPressed: () => _setReceived(amount),
                  child: Text(amount.toCurrency()),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Davon behalten',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Betrag nach Rueckgeld. Alles darueber ist Trinkgeld.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _finalPaidController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            decoration: const InputDecoration(
              labelText: 'Einbehalten',
              hintText: 'z. B. 15,00',
              prefixText: 'EUR ',
            ),
          ),
          const SizedBox(height: 10),
          _ActionChipGroup(
            children: [
              OutlinedButton(
                onPressed: _setFinalPaidToTotal,
                child: const Text('Nur Rechnungsbetrag'),
              ),
              if (_payment.receivedCents >= widget.totalCents)
                OutlinedButton(
                  onPressed: () => _setFinalPaid(_payment.receivedCents),
                  child: Text('Gesamtes Bargeld behalten'),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _PaymentSummaryCard(
                  label: 'Rueckgeld',
                  value: payment.changeCents.toCurrency(),
                  backgroundColor: scheme.surfaceContainerHighest,
                  foregroundColor: scheme.onSurface,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _PaymentSummaryCard(
                  label: 'Trinkgeld',
                  value: payment.tipCents.toCurrency(),
                  backgroundColor: payment.tipCents > 0
                      ? scheme.tertiaryContainer
                      : scheme.surfaceContainerHighest,
                  foregroundColor: payment.tipCents > 0
                      ? scheme.onTertiaryContainer
                      : scheme.onSurface,
                ),
              ),
            ],
          ),
          if (payment.outstandingCents > 0) ...[
            const SizedBox(height: 12),
            Text(
              'Es fehlen noch ${payment.outstandingCents.toCurrency()}.',
              style: TextStyle(color: scheme.error, fontWeight: FontWeight.w600),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ] else if (payment.finalPaidCents > payment.receivedCents) ...[
            const SizedBox(height: 12),
            Text(
              'Der einbehaltene Betrag ist hoeher als das erhaltene Bargeld.',
              style: TextStyle(color: scheme.error, fontWeight: FontWeight.w600),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 20),
          AppButton(
            label: 'Zahlung abschliessen',
            onPressed: isValid ? () => widget.onCheckout(payment) : null,
          ),
        ],
      ),
    );
  }

  void _onChanged() {
    setState(() {});
  }

  List<int> get _receivedSuggestions {
    final suggestions = <int>{
      if (widget.totalCents > 0) widget.totalCents,
      ..._commonCashValues.where((amount) => amount >= widget.totalCents),
      _roundUp(widget.totalCents, 500),
      _roundUp(widget.totalCents, 1000),
    }..remove(0);

    final sorted = suggestions.toList()..sort();
    return sorted.take(4).toList(growable: false);
  }

  void _setReceived(int cents) {
    _receivedController.text = _format(cents);
  }

  void _setFinalPaid(int cents) {
    _finalPaidController.text = _format(cents);
  }

  void _setFinalPaidToTotal() {
    _finalPaidController.text = _format(widget.totalCents);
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

  int _roundUp(int cents, int step) {
    if (cents <= 0) {
      return 0;
    }
    final remainder = cents % step;
    if (remainder == 0) {
      return cents;
    }
    return cents + step - remainder;
  }
}

class _ActionChipGroup extends StatelessWidget {
  const _ActionChipGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 10, runSpacing: 10, children: children);
  }
}

class _PaymentSummaryCard extends StatelessWidget {
  const _PaymentSummaryCard({
    required this.label,
    required this.value,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final String value;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(color: foregroundColor),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
