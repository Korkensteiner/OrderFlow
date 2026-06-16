import 'package:flutter/material.dart';

import '../../features/cash_register/pages/cash_register_page.dart';
import '../../features/cash_register/pages/cash_register_startup_page.dart';
import '../../features/cash_register/pages/host_access_page.dart';
import '../../features/cocktail_bar/pages/cocktail_bar_page.dart';
import '../../features/cocktail_bar/pages/scan_host_page.dart';
import '../../features/events/pages/event_selection_page.dart';
import '../../features/orders/pages/order_admin_page.dart';
import '../../features/products/pages/product_admin_page.dart';
import '../../features/revenue/pages/revenue_page.dart';
import '../../features/role_selection/pages/role_selection_page.dart';
import '../../features/settings/pages/settings_page.dart';
import '../../shared/constants/routes.dart';

class AppRouter {
  const AppRouter._();

  static const initialRoute = Routes.roleSelection;

  static Map<String, WidgetBuilder> get routes => {
    Routes.roleSelection: (_) => const RoleSelectionPage(),
    Routes.cashRegisterStartup: (_) => const CashRegisterStartupPage(),
    Routes.cashRegister: (_) => const CashRegisterPage(),
    Routes.hostAccess: (_) => const HostAccessPage(),
    Routes.events: (_) => const EventSelectionPage(),
    Routes.scanHost: (_) => const ScanHostPage(),
    Routes.cocktailBar: (_) => const CocktailBarPage(),
    Routes.orders: (_) => const OrderAdminPage(),
    Routes.products: (_) => const ProductAdminPage(),
    Routes.revenue: (_) => const RevenuePage(),
    Routes.settings: (_) => const SettingsPage(),
  };
}
