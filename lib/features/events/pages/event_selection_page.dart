import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/constants/routes.dart';
import '../../../shared/models/event.dart';
import '../../cash_register/providers/cart_provider.dart';
import '../../orders/providers/order_provider.dart';
import '../providers/event_provider.dart';

class EventSelectionPage extends StatefulWidget {
  const EventSelectionPage({super.key});

  @override
  State<EventSelectionPage> createState() => _EventSelectionPageState();
}

class _EventSelectionPageState extends State<EventSelectionPage> {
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
        title: const Text('Events'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createEvent,
        icon: const Icon(Icons.add),
        label: const Text('Neues Event'),
      ),
      body: Consumer<EventProvider>(
        builder: (context, events, _) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Waehle das aktive Event fuer die Kassa aus oder lege ein neues an.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: events.events.isEmpty
                      ? const Center(
                          child: Text(
                            'Noch keine Events vorhanden. Lege zuerst ein Event an.',
                            textAlign: TextAlign.center,
                          ),
                        )
                      : ListView.separated(
                          itemCount: events.events.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final event = events.events[index];
                            final isSelected = event.id == events.currentEventId;
                            return _EventTile(
                              event: event,
                              isSelected: isSelected,
                              onTap: () => events.selectEvent(event.id),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: events.currentEvent == null
                      ? null
                      : _continueToCashRegister,
                  child: Text(
                    events.currentEvent == null
                        ? 'Event auswaehlen'
                        : 'Mit "${events.currentEvent!.name}" weiter',
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _createEvent() async {
    final created = await showDialog<Event>(
      context: context,
      builder: (context) => const _EventFormDialog(),
    );
    if (created == null || !mounted) {
      return;
    }
    await context.read<EventProvider>().createEvent(created);
  }

  Future<void> _continueToCashRegister() async {
    final orderProvider = context.read<OrderProvider>();
    final cartProvider = context.read<CartProvider>();
    await orderProvider.load();
    if (!mounted) {
      return;
    }
    cartProvider.clear();
    Navigator.pushNamedAndRemoveUntil(
      context,
      Routes.cashRegister,
      (route) => route.settings.name == Routes.roleSelection,
    );
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({
    required this.event,
    required this.isSelected,
    required this.onTap,
  });

  final Event event;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: isSelected ? scheme.primaryContainer : scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_dateLabel(event.startDate)} bis ${_dateLabel(event.endDate)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked,
                color: isSelected ? scheme.primary : scheme.outline,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventFormDialog extends StatefulWidget {
  const _EventFormDialog();

  @override
  State<_EventFormDialog> createState() => _EventFormDialogState();
}

class _EventFormDialogState extends State<_EventFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Neues Event'),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Eventname'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Bitte einen Eventnamen eingeben.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _DateField(
                label: 'Startdatum',
                value: _startDate,
                onTap: () async {
                  final selected = await _pickDate(context, _startDate);
                  if (selected == null) {
                    return;
                  }
                  setState(() {
                    _startDate = selected;
                    if (_endDate.isBefore(_startDate)) {
                      _endDate = _startDate;
                    }
                  });
                },
              ),
              const SizedBox(height: 12),
              _DateField(
                label: 'Enddatum',
                value: _endDate,
                onTap: () async {
                  final selected = await _pickDate(context, _endDate);
                  if (selected == null) {
                    return;
                  }
                  setState(() {
                    _endDate = selected;
                  });
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Abbrechen'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Erstellen'),
        ),
      ],
    );
  }

  Future<DateTime?> _pickDate(BuildContext context, DateTime initial) {
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final name = _nameController.text.trim();
    final baseId = _slugify(name);
    Navigator.of(context).pop(
      Event(
        id: baseId.isEmpty
            ? DateTime.now().millisecondsSinceEpoch.toString()
            : baseId,
        name: name,
        startDate: DateTime(_startDate.year, _startDate.month, _startDate.day),
        endDate: DateTime(_endDate.year, _endDate.month, _endDate.day, 23, 59),
      ),
    );
  }

  String _slugify(String value) {
    var result = value.toLowerCase();
    result = result
        .replaceAll('ä', 'ae')
        .replaceAll('ö', 'oe')
        .replaceAll('ü', 'ue')
        .replaceAll('ß', 'ss');
    result = result.replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    result = result.replaceAll(RegExp(r'^-+|-+$'), '');
    return result;
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(_dateLabel(value)),
      ),
    );
  }
}

String _dateLabel(DateTime value) {
  final day = value.day.toString().padLeft(2, '0');
  final month = value.month.toString().padLeft(2, '0');
  return '$day.$month.${value.year}';
}
