import 'package:flutter/material.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/theme/pos_theme.dart';
import '../models/nav_destination.dart';

/// Collapsible navigation sidebar for tablet and desktop.
/// Collapses to `0px` (hidden like the mobile drawer) and expands to `240px`.
class SidebarNav extends StatelessWidget {
  const SidebarNav({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.extended,
    required this.showTables,
    this.onToggleExtended,
  });

  final AppDestination selected;
  final ValueChanged<AppDestination> onSelect;
  final bool extended;
  final bool showTables;
  final VoidCallback? onToggleExtended;

  static const double _expandedWidth = 240.0;

  @override
  Widget build(BuildContext context) {
    final destinations = AppDestination.values
        .where((d) => d != AppDestination.tables || showTables)
        .toList();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: extended ? _expandedWidth : 0.0,
      decoration: BoxDecoration(
        color: Colors.white,
        border: extended
            ? const Border(right: BorderSide(color: PosTheme.line))
            : null,
      ),
      child: ClipRect(
        child: OverflowBox(
          alignment: AlignmentDirectional.centerStart,
          minWidth: _expandedWidth,
          maxWidth: _expandedWidth,
          child: SizedBox(
            width: _expandedWidth,
            child: SafeArea(
              right: false,
              child: Column(
                children: [
                  _BrandHeader(onToggleExtended: onToggleExtended),
                  const Divider(height: 1, color: PosTheme.line),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: [
                        for (final destination in destinations) ...[
                          _SidebarItem(
                            destination: destination,
                            selected: selected == destination,
                            onTap: () => onSelect(destination),
                          ),
                          const SizedBox(height: 4),
                        ],
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: PosTheme.line),
                  const _UserFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({this.onToggleExtended});

  final VoidCallback? onToggleExtended;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return SizedBox(
      height: 72,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.storefront_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'ANGKORA',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: PosTheme.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            if (onToggleExtended != null)
              IconButton(
                onPressed: onToggleExtended,
                tooltip: context.tr.collapseSidebar,
                iconSize: 18,
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.menu_open_rounded,
                  color: PosTheme.muted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final AppDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final bgColor = selected
        ? primary.withValues(alpha: 0.1)
        : Colors.transparent;
    final fgColor = selected ? primary : const Color(0xFF555D6F);

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              Icon(
                selected ? destination.selectedIcon : destination.icon,
                size: 21,
                color: fgColor,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  destination.localizedLabel(context.tr),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: fgColor,
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserFooter extends StatelessWidget {
  const _UserFooter();

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: primary.withValues(alpha: 0.12),
            child: Text(
              'A',
              style: TextStyle(
                color: primary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tr.storeCashier,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: PosTheme.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  tr.registerOnline,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: PosTheme.muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
