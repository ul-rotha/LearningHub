import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/customers/ui/customer_form_page.dart';
import '../../features/customers/ui/customers_page.dart';
import '../../features/pos/pos_page.dart';
import '../../features/tables/ui/tables_page.dart';
import '../../features/pos/models/product.dart';
import '../../features/customers/models/customer.dart';
import '../../features/products/ui/product_form_page.dart';
import '../../features/products/ui/products_page.dart';
import '../../features/settings/settings_page.dart';
import '../../features/shell/models/nav_destination.dart';
import '../../features/shell/widgets/app_shell.dart';
import '../../features/shell/widgets/placeholder_page.dart';

/// Application-wide GoRouter configuration using a shared [ShellRoute].
final GoRouter appRouter = GoRouter(
  initialLocation: AppDestination.pos.path,
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        final selected = AppDestination.fromLocation(state.uri.path);
        return AppShell(selected: selected, child: child);
      },
      routes: [
        GoRoute(
          path: AppDestination.pos.path,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: PosPage()),
        ),
        GoRoute(
          path: AppDestination.orders.path,
          pageBuilder: (context, state) => NoTransitionPage(
            child: PlaceholderFeaturePage(
              destination: AppDestination.orders,
              subtitle:
                  'Track recent transactions, receipts, and refunds from your register.',
              onOpenPos: () => context.go(AppDestination.pos.path),
            ),
          ),
        ),
        GoRoute(
          path: AppDestination.inventory.path,
          name: 'products',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: ProductsPage()),
          routes: [
            GoRoute(
              path: 'new',
              name: 'product-new',
              pageBuilder: (context, state) => CustomTransitionPage(
                child: const ProductFormPage(),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) =>
                        FadeTransition(opacity: animation, child: child),
              ),
            ),
            GoRoute(
              path: ':id/edit',
              name: 'product-edit',
              pageBuilder: (context, state) => CustomTransitionPage(
                child: ProductFormPage(existing: state.extra as Product?),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) =>
                        FadeTransition(opacity: animation, child: child),
              ),
            ),
          ],
        ),
        GoRoute(
          path: AppDestination.customers.path,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: CustomersPage()),
          routes: [
            GoRoute(
              path: 'new',
              name: 'customer-new',
              pageBuilder: (context, state) => CustomTransitionPage(
                child: const CustomerFormPage(),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) =>
                        FadeTransition(opacity: animation, child: child),
              ),
            ),
            GoRoute(
              path: ':id/edit',
              name: 'customer-edit',
              pageBuilder: (context, state) => CustomTransitionPage(
                child: CustomerFormPage(existing: state.extra as Customer?),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) =>
                        FadeTransition(opacity: animation, child: child),
              ),
            ),
          ],
        ),
        GoRoute(
          path: AppDestination.reports.path,
          pageBuilder: (context, state) => NoTransitionPage(
            child: PlaceholderFeaturePage(
              destination: AppDestination.reports,
              subtitle:
                  'View daily sales summaries, payment breakdowns, and taxes.',
              onOpenPos: () => context.go(AppDestination.pos.path),
            ),
          ),
        ),
        GoRoute(
          path: AppDestination.tables.path,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: TablesPage()),
        ),
        GoRoute(
          path: AppDestination.settings.path,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: SettingsPage()),
        ),
      ],
    ),
  ],
);
