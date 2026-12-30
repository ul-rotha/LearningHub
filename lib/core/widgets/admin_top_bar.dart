import 'package:flutter/material.dart';

import '../theme/pos_theme.dart';
import 'gentle_dialog.dart';

class AdminTopBar extends StatelessWidget {
  const AdminTopBar({
    super.key,
    required this.title,
    this.itemCount = 0,
    this.onScan,
    this.showScan = true,
  });

  final String title;
  final int itemCount;
  final VoidCallback? onScan;
  final bool showScan;

  @override
  Widget build(BuildContext context) {
    // Extend the white bar behind the status bar, but keep its content below it.
    final topPadding = MediaQuery.paddingOf(context).top;
    return Container(
      height: 72 + topPadding,
      padding: EdgeInsets.only(top: topPadding, left: 24, right: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: PosTheme.line)),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: PosTheme.ink,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          const SizedBox(width: 8),
          const SizedBox(width: 8),
          if (showScan) ...[
            _AdminHeaderIcon(
              icon: Icons.qr_code_scanner_rounded,
              onPressed:
                  onScan ??
                  () => _showMessage(context, 'Barcode scanning is unavailable.'),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  void _showMessage(BuildContext context, String message) {
    showGentleDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unavailable'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class AdminHeaderIcon extends StatelessWidget {
  const AdminHeaderIcon({
    super.key,
    required this.icon,
    required this.onPressed,
    this.badge = false,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final bool badge;

  @override
  Widget build(BuildContext context) =>
      _AdminHeaderIcon(icon: icon, onPressed: onPressed, badge: badge);
}

class _AdminHeaderIcon extends StatelessWidget {
  const _AdminHeaderIcon({
    required this.icon,
    required this.onPressed,
    this.badge = false,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final bool badge;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: 'Open',
    style: IconButton.styleFrom(
      foregroundColor: const Color(0xFF555D6F),
      backgroundColor: Colors.white,
      side: const BorderSide(color: PosTheme.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
    ),
    icon: Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon, size: 18),
        if (badge)
          Positioned(
            top: -3,
            right: -3,
            child: Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                color: Color(0xFFEF6670),
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    ),
  );
}
