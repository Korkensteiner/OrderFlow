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
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Zahlung',
            style: Theme.of(context).textTheme.titleLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Text(
            'Zu zahlen: ${widget.totalCents.toCurrency()}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _receivedController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Bekommen in EUR'),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final amount in _receivedSuggestions)
                OutlinedButton(
                  onPressed: () => _setReceived(amount),
                  child: Text(amount.toCurrency()),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _finalPaidController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Gast gibt final in EUR',
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: _setFinalPaidToTotal,
                child: const Text('Kein Trinkgeld'),
              ),
              if (_payment.receivedCents >= widget.totalCents)
                OutlinedButton(
                  onPressed: () => _setFinalPaid(_payment.receivedCents),
                  child: Text(
                    'Gast gibt alles ${_payment.receivedCents.toCurrency()}',
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Retour: ${payment.changeCents.toCurrency()}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            'Trinkgeld: ${payment.tipCents.toCurrency()}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (payment.outstandingCents > 0) ...[
            const SizedBox(height: 4),
            Text(
              'Es fehlen ${payment.outstandingCents.toCurrency()}.',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ] else if (payment.finalPaidCents > payment.receivedCents) ...[
            const SizedBox(height: 4),
            Text(
              'Finalbetrag ist groesser als bekommen.',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          AppButton(
            label: 'Auftrag abschliessen',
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
