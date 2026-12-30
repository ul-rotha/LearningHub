import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/theme/pos_theme.dart';
import '../../../core/widgets/gentle_dialog.dart';
import '../models/pos_order.dart';
import '../providers/pos_providers.dart';

/// Opens a clean checkout confirmation dialog with cash tendered calculation.
Future<PosOrder?> showCheckoutDialog(BuildContext context) {
  return showGentleDialog<PosOrder>(
    context: context,
    builder: (_) => const _CheckoutDialog(),
  );
}

class _CheckoutDialog extends ConsumerStatefulWidget {
  const _CheckoutDialog();

  @override
  ConsumerState<_CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends ConsumerState<_CheckoutDialog> {
  late final TextEditingController _tenderedController;

  @override
  void initState() {
    super.initState();
    final total = ref.read(cartProvider).total;
    _tenderedController = TextEditingController(text: total.toStringAsFixed(2));
  }

  @override
  void dispose() {
    _tenderedController.dispose();
    super.dispose();
  }

  double get _tendered =>
      double.tryParse(_tenderedController.text.trim()) ?? 0.0;

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final isCash = cart.paymentMethod == PaymentMethod.cash;
    final change = _tendered - cart.total;
    final canComplete = !isCash || _tendered >= cart.total - 0.001;

    final quickAmounts = <double>{
      cart.total,
      ((cart.total / 5).ceil() * 5).toDouble(),
      ((cart.total / 10).ceil() * 10).toDouble(),
      ((cart.total / 20).ceil() * 20).toDouble(),
    }.toList()..sort();

    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              cart.paymentMethod.icon,
              color: Theme.of(context).colorScheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              context.tr.completePayment,
              style: const TextStyle(
                color: PosTheme.ink,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: PosTheme.canvas,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: PosTheme.line),
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr.amountDue,
                          style: const TextStyle(
                            color: PosTheme.muted,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${cart.itemCount} items • ${cart.paymentMethod.label}',
                          style: const TextStyle(
                            color: PosTheme.ink,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      '\$${cart.total.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              if (isCash) ...[
                const SizedBox(height: 16),
                TextField(
                  controller: _tenderedController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: context.tr.cashReceived,
                    prefixText: '\$ ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final amount in quickAmounts)
                      ActionChip(
                        label: Text('\$${amount.toStringAsFixed(2)}'),
                        onPressed: () {
                          _tenderedController.text = amount.toStringAsFixed(2);
                          setState(() {});
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      context.tr.changeDue,
                      style: const TextStyle(
                        color: PosTheme.muted,
                        fontSize: 14,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      change >= 0
                          ? '\$${change.toStringAsFixed(2)}'
                          : 'Short \$${(-change).toStringAsFixed(2)}',
                      style: TextStyle(
                        color: change >= 0
                            ? const Color(0xFF16A34A)
                            : const Color(0xFFDC2626),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.tr.cancel),
        ),
        FilledButton(
          onPressed: canComplete
              ? () {
                  final paid = isCash ? _tendered : cart.total;
                  final order = ref
                      .read(completedOrdersProvider.notifier)
                      .recordOrder(cart: cart, amountPaid: paid);
                  ref.read(cartProvider.notifier).clear();
                  Navigator.pop(context, order);
                }
              : null,
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(context.tr.confirmPayment),
        ),
      ],
    );
  }
}
