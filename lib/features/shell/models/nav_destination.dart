import 'package:flutter/material.dart';

import '../../../core/localization/app_strings.dart';

/// Top-level navigation destinations for the ANGKORA application shell.
enum AppDestination {
  pos(
    path: '/pos',
    label: 'Point of Sale',
    shortLabel: 'POS',
    icon: Icons.point_of_sale_outlined,
    selectedIcon: Icons.point_of_sale_rounded,
  ),
  orders(
    path: '/orders',
    label: 'Orders',
    shortLabel: 'Orders',
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long_rounded,
  ),
  inventory(
    path: '/inventory',
    label: 'Inventory',
    shortLabel: 'Stock',
    icon: Icons.inventory_2_outlined,
    selectedIcon: Icons.inventory_2_rounded,
  ),
  customers(
    path: '/customers',
    label: 'Customers',
    shortLabel: 'Customers',
    icon: Icons.people_outline_rounded,
    selectedIcon: Icons.people_rounded,
  ),
  reports(
    path: '/reports',
    label: 'Reports',
    shortLabel: 'Reports',
    icon: Icons.bar_chart_outlined,
    selectedIcon: Icons.bar_chart_rounded,
  ),
  tables(
    path: '/tables',
    label: 'Tables',
    shortLabel: 'Tables',
    icon: Icons.table_restaurant_outlined,
    selectedIcon: Icons.table_restaurant_rounded,
  ),
  settings(
    path: '/settings',
    label: 'Settings',
    shortLabel: 'Settings',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings_rounded,
  );

  const AppDestination({
    required this.path,
    required this.label,
    required this.shortLabel,
    required this.icon,
    required this.selectedIcon,
  });

  final String path;
  final String label;
  final String shortLabel;
  final IconData icon;
  final IconData selectedIcon;

  /// Returns the localized label for this destination.
  String localizedLabel(AppStrings tr) {
    return switch (this) {
      AppDestination.pos => tr.pointOfSale,
      AppDestination.orders => tr.orders,
      AppDestination.inventory => tr.inventory,
      AppDestination.customers => tr.customers,
      AppDestination.reports => tr.reports,
      AppDestination.tables => tr.tables,
      AppDestination.settings => tr.settings,
    };
  }

  /// Resolves the active destination from the current GoRouter location.
  static AppDestination fromLocation(String location) {
    for (final destination in AppDestination.values) {
      if (location == destination.path ||
          location.startsWith('${destination.path}/')) {
        return destination;
      }
    }
    return AppDestination.pos;
  }
}
