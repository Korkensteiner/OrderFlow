import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/services/device_info_service.dart';
import '../../../core/server/local_server.dart';
import '../../../shared/constants/routes.dart';
import '../../../shared/dto/host_connection_payload.dart';
import '../../../shared/models/cash_payment.dart';
import '../../orders/providers/order_provider.dart';
import '../../products/providers/product_provider.dart';
import '../../settings/providers/settings_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/cart_summary.dart';
import '../widgets/payment_panel.dart';
import '../widgets/product_grid.dart';

class CashRegisterPage extends StatefulWidget {
  const CashRegisterPage({super.key});

  @override
  State<CashRegisterPage> createState() => _CashRegisterPageState();
}

class _CashRegisterPageState extends State<CashRegisterPage> {
  bool _showQrCode = false;

  static const _deviceInfoService = DeviceInfoService();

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

          return FutureBuilder<String>(
            future: _deviceInfoService.localIpAddress(),
            builder: (context, snapshot) {
              final host = snapshot.data;
              return Consumer3<ProductProvider, CartProvider, SettingsProvider>(
                builder: (context, productProvider, cart, settings, _) {
                  final payload = host == null
                      ? null
                      : HostConnectionPayload(
                          host: host,
                          port: LocalServer().port,
                          token: settings.accessToken,
                        );
                  final hostAddress =
                      payload?.httpUrl ?? 'Host wird ermittelt...';
                  final sidePanel = Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CartSummary(
                        items: cart.items,
                        totalCents: cart.totalCents,
                      ),
                      const SizedBox(height: 16),
                      PaymentPanel(
                        totalCents: cart.totalCents,
                        canCheckout: cart.items.isNotEmpty,
                        onCheckout: (payment) {
                          _checkout(context, payment);
                        },
                      ),
                    ],
                  );

                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Wrap(
                              spacing: 16,
                              runSpacing: 12,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              alignment: WrapAlignment.spaceBetween,
                              children: [
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 420,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text(
                                        'Bar-Geraet verbinden',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Host erreichbar unter $hostAddress',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 8),
                                      OutlinedButton.icon(
                                        onPressed: payload == null
                                            ? null
                                            : () {
                                                setState(() {
                                                  _showQrCode = !_showQrCode;
                                                });
                                              },
                                        icon: Icon(
                                          _showQrCode
                                              ? Icons.visibility_off_outlined
                                              : Icons.qr_code_2_outlined,
                                        ),
                                        label: Text(
                                          _showQrCode
                                              ? 'QR-Code ausblenden'
                                              : 'QR-Code anzeigen',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (payload != null && _showQrCode)
                                  QrImageView(
                                    data: payload.qrData,
                                    size: 160,
                                    backgroundColor: Colors.white,
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: wide
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: ProductGrid(
                                        products: productProvider.products,
                                        onSelected: cart.addProduct,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    SizedBox(
                                      width: 320,
                                      child: SingleChildScrollView(
                                        child: sidePanel,
                                      ),
                                    ),
                                  ],
                                )
                              : ListView(
                                  children: [
                                    SizedBox(
                                      height: 420,
                                      child: ProductGrid(
                                        products: productProvider.products,
                                        onSelected: cart.addProduct,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    sidePanel,
                                  ],
                                ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
