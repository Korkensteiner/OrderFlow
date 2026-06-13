import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../features/cash_register/providers/cart_provider.dart';
import '../features/cocktail_bar/providers/bar_orders_provider.dart';
import '../features/orders/providers/order_provider.dart';
import '../features/products/providers/product_provider.dart';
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
        ChangeNotifierProvider(
          create: (_) => ProductProvider()..loadProducts(),
        ),
        ChangeNotifierProvider(create: (_) => OrderProvider()..load()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => BarOrdersProvider()),
      ],
      child: MaterialApp(
        title: 'Orderflow',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        routes: AppRouter.routes,
        initialRoute: AppRouter.initialRoute,
      ),
    );
  }
}
