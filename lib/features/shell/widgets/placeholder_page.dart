import 'package:flutter/material.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/theme/pos_theme.dart';
import '../models/nav_destination.dart';

/// Clean placeholder page for secondary navigation sections
/// until their dedicated features are connected to HubApi.
class PlaceholderFeaturePage extends StatelessWidget {
  const PlaceholderFeaturePage({
    super.key,
    required this.destination,
    this.subtitle,
    this.onOpenPos,
  });

  final AppDestination destination;
  final String? subtitle;
  final VoidCallback? onOpenPos;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PosTheme.line),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    destination.selectedIcon,
                    color: primary,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  destination.localizedLabel(context.tr),
                  style: const TextStyle(
                    color: PosTheme.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle ??
                      'This module is ready to be connected to your backend API.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: PosTheme.muted,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                if (onOpenPos != null) ...[
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: onOpenPos,
                    style: FilledButton.styleFrom(
                      backgroundColor: primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.point_of_sale_rounded, size: 18),
                    label: Text(context.tr.goToPos),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
