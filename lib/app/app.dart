import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../features/cash_register/providers/cart_provider.dart';
import '../features/cocktail_bar/providers/bar_orders_provider.dart';
import '../features/events/providers/event_provider.dart';
import '../features/orders/providers/order_provider.dart';
import '../features/products/providers/product_provider.dart';
import '../features/revenue/providers/revenue_provider.dart';
import '../features/settings/providers/settings_provider.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class OrderflowApp extends StatelessWidget {
  const OrderflowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()..load()),
        ChangeNotifierProxyProvider<SettingsProvider, EventProvider>(
          create: (_) => EventProvider(),
          update: (_, settings, events) =>
              (events ?? EventProvider())..attachSettings(settings),
        ),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProxyProvider<OrderProvider, RevenueProvider>(
          create: (_) => RevenueProvider(),
          update: (_, orders, revenue) =>
              (revenue ?? RevenueProvider())..updateOrders(orders.orders),
        ),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => BarOrdersProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) => MaterialApp(
          title: 'Orderflow',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settings.themeMode,
          routes: AppRouter.routes,
          initialRoute: AppRouter.initialRoute,
        ),
      ),
    );
  }
}
