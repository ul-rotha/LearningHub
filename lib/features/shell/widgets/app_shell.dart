import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/app_breakpoints.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/pos_theme.dart';
import '../../../core/widgets/admin_top_bar.dart';
import '../../products/logic/product_providers.dart';
import '../models/nav_destination.dart';
import 'sidebar_nav.dart';

/// Main responsive application shell wrapped by GoRouter's [ShellRoute]:
/// - Mobile (`< 600px`): AppBar + Drawer
/// - Tablet (`600px .. < 1100px`): Collapsed sidebar (expandable)
/// - Desktop (`>= 1100px`): Extended sidebar (collapsible)
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.selected, required this.child});

  final AppDestination selected;
  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  bool? _sidebarExpandedOverride;

  void _onSelectDestination(AppDestination destination) {
    if (widget.selected == destination) return;

    // Trigger a fresh fake API fetch & skeleton loading when switching pages.
    if (destination == AppDestination.pos ||
        destination == AppDestination.inventory) {
      ref.invalidate(productListProvider);
    }

    context.go(destination.path);
  }

  @override
  Widget build(BuildContext context) {
    final screenType = AppBreakpoints.of(context);

    if (screenType == DeviceScreenType.mobile) {
      return _MobileShell(
        selected: widget.selected,
        onSelect: _onSelectDestination,
        body: widget.child,
      );
    }

    final defaultExpanded = screenType == DeviceScreenType.desktop;
    final extended = _sidebarExpandedOverride ?? defaultExpanded;
    final topPadding = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: PosTheme.canvas,
      // Keep the layout full-screen; the soft keyboard overlays the UI instead
      // of resizing it (avoids RenderFlex overflow when the keyboard opens).
      resizeToAvoidBottomInset: false,
      body: Row(
        children: [
          SidebarNav(
            selected: widget.selected,
            onSelect: _onSelectDestination,
            extended: extended,
            onToggleExtended: () {
              setState(() => _sidebarExpandedOverride = !extended);
            },
          ),
          Expanded(
            child: SafeArea(
              top: false,
              left: false,
              child: Column(
                children: [
                  Row(
                    children: [
                      if (!extended)
                        Container(
                          height: 72 + topPadding,
                          padding: EdgeInsets.only(top: topPadding, left: 12),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            border: Border(
                              bottom: BorderSide(color: PosTheme.line),
                            ),
                          ),
                          child: IconButton(
                            tooltip: context.tr.expandSidebar,
                            onPressed: () {
                              setState(() => _sidebarExpandedOverride = true);
                            },
                            icon: const Icon(
                              Icons.menu_rounded,
                              color: PosTheme.ink,
                            ),
                          ),
                        ),
                      Expanded(
                        child: AdminTopBar(
                          title: widget.selected.localizedLabel(context.tr),
                          showScan: widget.selected == AppDestination.pos,
                        ),
                      ),
                    ],
                  ),
                  Expanded(child: widget.child),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileShell extends StatelessWidget {
  const _MobileShell({
    required this.selected,
    required this.onSelect,
    required this.body,
  });

  final AppDestination selected;
  final ValueChanged<AppDestination> onSelect;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PosTheme.canvas,
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: PosTheme.line),
        ),
        title: Text(
          selected.localizedLabel(context.tr),
          style: const TextStyle(
            color: PosTheme.ink,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          if (selected == AppDestination.pos)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: AdminHeaderIcon(
                icon: Icons.qr_code_scanner_rounded,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Barcode scanning is unavailable.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.storefront_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'ANGKORA',
                      style: TextStyle(
                        color: PosTheme.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: PosTheme.line),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    for (final destination in AppDestination.values)
                      ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        selected: selected == destination,
                        selectedTileColor: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.1),
                        selectedColor: Theme.of(context).colorScheme.primary,
                        leading: Icon(
                          selected == destination
                              ? destination.selectedIcon
                              : destination.icon,
                        ),
                        title: Text(
                          destination.localizedLabel(context.tr),
                          style: TextStyle(
                            fontWeight: selected == destination
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          onSelect(destination);
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: body,
    );
  }
}
