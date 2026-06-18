import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/database/database_service.dart';
import '../../../core/services/backup_service.dart';
import '../../../core/server/local_server.dart';
import '../../../shared/constants/routes.dart';
import '../../events/providers/event_provider.dart';
import '../../events/repositories/event_repository.dart';
import '../../orders/providers/order_provider.dart';
import '../../orders/repositories/order_repository.dart';
import '../../products/providers/product_provider.dart';
import '../../products/repositories/product_repository.dart';
import '../../settings/providers/settings_provider.dart';

class CashRegisterStartupPage extends StatefulWidget {
  const CashRegisterStartupPage({super.key});

  @override
  State<CashRegisterStartupPage> createState() =>
      _CashRegisterStartupPageState();
}

class _CashRegisterStartupPageState extends State<CashRegisterStartupPage> {
  final _backupService = BackupService();
  double _progress = 0;
  String _message = 'System wird gestartet...';
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startup();
    });
  }

  Future<void> _startup() async {
    final productProvider = context.read<ProductProvider>();
    final orderProvider = context.read<OrderProvider>();
    final eventProvider = context.read<EventProvider>();
    final settingsProvider = context.read<SettingsProvider>();
    final database = DatabaseService();

    try {
      await _runStep('Datenbank wird gestartet...', 0.25, () async {
        await database.open();
      });
      await _runStep('Einstellungen werden geladen...', 0.35, () async {
        await settingsProvider.load();
      });
      await _runStep('Backups werden geprueft...', 0.4, () async {
        await _backupService.restoreLatestAvailable(
          settings: settingsProvider,
          database: database,
        );
        await settingsProvider.load();
      });
      await _runStep('Produkt-Repository wird initialisiert...', 0.45, () {
        productProvider.initialize(ProductRepository(database: database));
      });
      await _runStep('Event-Repository wird initialisiert...', 0.55, () {
        eventProvider.initialize(EventRepository(database: database));
      });
      await _runStep('Auftrags-Repository wird initialisiert...', 0.65, () {
        orderProvider.initialize(
          OrderRepository(
            database: database,
            currentEventId: () => eventProvider.currentEventId,
          ),
        );
      });
      await _runStep('Events werden geladen...', 0.72, () {
        return eventProvider.loadEvents();
      });
      await _runStep('Produkte werden geladen...', 0.8, () {
        return productProvider.loadProducts();
      });
      await _runStep('Auftraege werden geladen...', 0.95, () async {
        if (eventProvider.currentEventId == null) {
          return;
        }
        await orderProvider.load();
      });
      await _runStep('Backup wird aktualisiert...', 0.98, () async {
        await _backupService.backupNow(
          settings: settingsProvider,
          database: database,
        );
      });
      await _runStep('Lokaler Server wird gestartet...', 1, () {
        return LocalServer().start(
          eventRepository: eventProvider.repository,
          productRepository: productProvider.repository,
          orderRepository: orderProvider.repository,
          accessToken: settingsProvider.accessToken,
          currentEventId: () => eventProvider.currentEventId,
          onOrdersChanged: orderProvider.load,
        );
      });

      if (!mounted) {
        return;
      }

      setState(() {
        _message = 'System ist bereit.';
        _progress = 1;
        _hasError = false;
      });
      await Future<void>.delayed(const Duration(milliseconds: 250));

      if (!mounted) {
        return;
      }
      Navigator.pushReplacementNamed(context, Routes.events);
    } catch (error, stackTrace) {
      debugPrint('Cash register startup failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) {
        return;
      }
      setState(() {
        _message = 'System konnte nicht gestartet werden: $error';
        _progress = 0;
        _hasError = true;
      });
    }
  }

  Future<void> _runStep(
    String message,
    double progress,
    FutureOr<void> Function() action,
  ) async {
    if (!mounted) {
      return;
    }

    setState(() {
      _message = message;
      _progress = progress;
      _hasError = false;
    });
    await action();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Registrierkasse',
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(value: _progress),
                  const SizedBox(height: 12),
                  Text(_message, textAlign: TextAlign.center),
                  if (_hasError) ...[
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _startup,
                      child: const Text(
                        'Erneut versuchen',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
