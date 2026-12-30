import 'package:go_router/go_router.dart';

import '../../features/customers/ui/customers_page.dart';
import '../../features/pos/pos_page.dart';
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
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: ProductsPage()),
        ),
        GoRoute(
          path: AppDestination.customers.path,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: CustomersPage()),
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
          path: AppDestination.settings.path,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: SettingsPage()),
        ),
      ],
    ),
  ],
);
