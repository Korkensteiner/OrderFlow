import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/websocket_client.dart';
import '../../../shared/constants/routes.dart';
import '../../../shared/constants/server_constants.dart';
import '../../../shared/dto/update_status_request.dart';
import '../../../shared/enums/order_status.dart';
import '../../../shared/models/event.dart';
import '../../../shared/models/order.dart';
import '../../settings/providers/settings_provider.dart';
import '../providers/bar_orders_provider.dart';
import '../widgets/order_status_column.dart';

class CocktailBarPage extends StatefulWidget {
  const CocktailBarPage({super.key});

  @override
  State<CocktailBarPage> createState() => _CocktailBarPageState();
}

class _CocktailBarPageState extends State<CocktailBarPage> {
  final _websocketClient = WebsocketClient();
  ApiClient? _apiClient;
  StreamSubscription? _eventSubscription;
  bool _isLoading = true;
  String? _error;
  String? _baseUrl;
  Event? _activeEvent;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _connect();
    });
  }

  @override
  void dispose() {
    _eventSubscription?.cancel();
    _websocketClient.dispose();
    _apiClient?.close();
    super.dispose();
  }

  Future<void> _connect() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final settings = context.read<SettingsProvider>();
      final barOrders = context.read<BarOrdersProvider>();
      await settings.load();
      final host = settings.host;
      final port = settings.port;
      final accessToken = settings.accessToken;
      final baseUrl = _normalizeBaseUrl(host, port);
      final websocketUrl = _websocketUrl(host, port);
      final apiClient = ApiClient(
        baseUrl: baseUrl,
        accessToken: accessToken,
      );

      Event? activeEvent;
      try {
        activeEvent = await apiClient.loadActiveEvent();
      } catch (_) {
        activeEvent = null;
      }
      final orders = await apiClient.loadOpenOrders();
      if (!mounted) {
        return;
      }
      barOrders.replaceAll(orders);

      await _eventSubscription?.cancel();
      await _websocketClient.connect(websocketUrl, accessToken: accessToken);
      _eventSubscription = _websocketClient.events.listen((event) {
        if (event.type == 'order_created') {
          final order = Order.fromJson(
            Map<String, Object?>.from(event.payload['order'] as Map),
          );
          barOrders.upsert(order);
        }
        if (event.type == 'order_status_updated') {
          barOrders.updateStatus(
            event.payload['orderId'] as String,
            OrderStatus.values.byName(event.payload['status'] as String),
          );
        }
      });

      _apiClient?.close();
      _apiClient = apiClient;
      setState(() {
        _baseUrl = baseUrl;
        _activeEvent = activeEvent;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = 'Verbindung zum Host fehlgeschlagen: $error';
        _isLoading = false;
      });
    }
  }

  Future<void> _updateStatus(Order order, OrderStatus status) async {
    try {
      final apiClient = _apiClient;
      if (apiClient == null) {
        throw StateError('Keine Verbindung zum Host.');
      }
      await apiClient.updateOrderStatus(
        UpdateStatusRequest(orderId: order.id, status: status),
      );
      if (!mounted) {
        return;
      }
      context.read<BarOrdersProvider>().updateStatus(order.id, status);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status konnte nicht gespeichert werden: $error'),
        ),
      );
    }
  }

  String _normalizeBaseUrl(String host, int port) {
    if (host.startsWith('http://') || host.startsWith('https://')) {
      return host.contains(':$port') ? host : '$host:$port';
    }
    return 'http://$host:$port';
  }

  String _websocketUrl(String host, int port) {
    final normalizedHost = host
        .replaceFirst('http://', '')
        .replaceFirst('https://', '')
        .split(':')
        .first;
    return 'ws://$normalizedHost:$port${ServerConstants.websocketPath}';
  }

  @override
  Widget build(BuildContext context) {
    final visibleStatuses = [
      OrderStatus.newIn,
      OrderStatus.inWork,
      OrderStatus.later,
    ];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Zurueck',
          onPressed: () {
            Navigator.pushReplacementNamed(context, Routes.roleSelection);
          },
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(
          _activeEvent == null
              ? (_baseUrl == null ? 'Bar' : 'Bar - $_baseUrl')
              : 'Bar - ${_activeEvent!.name}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Host QR scannen',
            onPressed: () => Navigator.pushReplacementNamed(
              context,
              Routes.scanHost,
            ),
            icon: const Icon(Icons.qr_code_scanner),
          ),
          IconButton(
            tooltip: 'Einstellungen',
            onPressed: () => Navigator.pushNamed(context, Routes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
          IconButton(
            tooltip: 'Neu verbinden',
            onPressed: _connect,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _connect,
                        child: const Text(
                          'Erneut verbinden',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 900;

                  return Consumer<BarOrdersProvider>(
                    builder: (context, orders, _) {
                      final header = _activeEvent == null
                          ? null
                          : Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _activeEvent!.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${_dateLabel(_activeEvent!.startDate)} bis ${_dateLabel(_activeEvent!.endDate)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onPrimaryContainer
                                              .withAlpha(220),
                                        ),
                                  ),
                                ],
                              ),
                            );
                      if (!wide) {
                        return ListView(
                          children: [
                            if (header case final header?) header,
                            for (var index = 0;
                                index < visibleStatuses.length;
                                index++) ...[
                              if (index > 0) const SizedBox(height: 20),
                              OrderStatusColumn(
                                status: visibleStatuses[index],
                                orders: orders.byStatus(visibleStatuses[index]),
                                onStatusChanged: _updateStatus,
                                expanded: false,
                              ),
                            ],
                          ],
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (header case final header?) header,
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final status in visibleStatuses) ...[
                                  OrderStatusColumn(
                                    status: status,
                                    orders: orders.byStatus(status),
                                    onStatusChanged: _updateStatus,
                                  ),
                                  if (status != visibleStatuses.last)
                                    const SizedBox(width: 12),
                                ],
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
      ),
    );
  }
}

String _dateLabel(DateTime value) {
  final day = value.day.toString().padLeft(2, '0');
  final month = value.month.toString().padLeft(2, '0');
  return '$day.$month.${value.year}';
}
