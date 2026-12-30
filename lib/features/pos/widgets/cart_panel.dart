import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/theme/pos_theme.dart';
import '../models/cart_item.dart';
import '../models/pos_order.dart';
import '../providers/pos_providers.dart';

/// Current order / cart panel displayed as a side column on tablet/desktop
/// or inside a bottom sheet on mobile screens.
class CartPanel extends ConsumerWidget {
  const CartPanel({
    super.key,
    required this.onCheckout,
    this.isModalSheet = false,
  });

  final VoidCallback onCheckout;
  final bool isModalSheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: isModalSheet
            ? null
            : const Border(left: BorderSide(color: PosTheme.line)),
        borderRadius: isModalSheet
            ? const BorderRadius.vertical(top: Radius.circular(20))
            : null,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Keep the totals/actions footer bounded so it can scroll instead of
          // pushing the whole cart column into overflow when the keyboard opens.
          final textScale = MediaQuery.textScalerOf(context).scale(16.0) / 16.0;
          final reservedHeight = (isModalSheet ? 92.0 : 78.0) * textScale;
          final usableHeight = (constraints.maxHeight - reservedHeight).clamp(
            0.0,
            double.infinity,
          );
          final footerMaxHeight = usableHeight * 0.65;
          return Column(
            children: [
              if (isModalSheet) ...[
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: PosTheme.line,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ],
              // Cart header
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              context.tr.currentOrder,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: PosTheme.ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${cart.itemCount}',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!cart.isEmpty) ...[
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: cartNotifier.clear,
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFFDC2626),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 34),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 17,
                        ),
                        label: Text(context.tr.clear),
                      ),
                    ],
                  ],
                ),
              ),
              const Divider(height: 1, color: PosTheme.line),
              // Cart items list
              Expanded(
                child: cart.isEmpty
                    ? const _EmptyCartState()
                    : ListView.separated(
                        padding: const EdgeInsets.all(14),
                        itemCount: cart.items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = cart.items[index];
                          return _CartItemTile(
                            item: item,
                            onIncrement: () =>
                                cartNotifier.increment(item.product.id),
                            onDecrement: () =>
                                cartNotifier.decrement(item.product.id),
                            onRemove: () =>
                                cartNotifier.remove(item.product.id),
                          );
                        },
                      ),
              ),
              const Divider(height: 1, color: PosTheme.line),
              // Payment & totals footer
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: footerMaxHeight),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            for (final method in PaymentMethod.values) ...[
                              Expanded(
                                child: _PaymentMethodChip(
                                  method: method,
                                  selected: cart.paymentMethod == method,
                                  onTap: () =>
                                      cartNotifier.setPaymentMethod(method),
                                ),
                              ),
                              if (method != PaymentMethod.values.last)
                                const SizedBox(width: 8),
                            ],
                          ],
                        ),
                        const SizedBox(height: 14),
                        _SummaryRow(
                          label: context.tr.subtotal,
                          value: cart.subtotal,
                        ),
                        if (cart.discountAmount > 0) ...[
                          const SizedBox(height: 6),
                          _SummaryRow(
                            label:
                                'Discount (${cart.discountPercent.toStringAsFixed(0)}%)',
                            value: -cart.discountAmount,
                            valueColor: const Color(0xFF16A34A),
                          ),
                        ],
                        const SizedBox(height: 6),
                        _SummaryRow(
                          label:
                              '${context.tr.tax} (${(kPosTaxRate * 100).toStringAsFixed(0)}%)',
                          value: cart.tax,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(height: 1, color: PosTheme.line),
                        ),
                        Row(
                          children: [
                            Text(
                              context.tr.total,
                              style: const TextStyle(
                                color: PosTheme.ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '\$${cart.total.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: FilledButton.icon(
                            onPressed: cart.isEmpty ? null : onCheckout,
                            style: FilledButton.styleFrom(
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.primary,
                              disabledBackgroundColor: PosTheme.line,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 20,
                            ),
                            label: Text(
                              cart.isEmpty
                                  ? context.tr.addItemsToCheckout
                                  : context.tr.chargeAmount(cart.total),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final CartItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: PosTheme.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: PosTheme.line),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: item.product.accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              item.product.icon,
              color: item.product.accentColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: PosTheme.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '\$${item.product.price.toStringAsFixed(2)} each',
                  style: const TextStyle(color: PosTheme.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _QtyButton(icon: Icons.remove_rounded, onTap: onDecrement),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '${item.quantity}',
                      style: const TextStyle(
                        color: PosTheme.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  _QtyButton(
                    icon: Icons.add_rounded,
                    onTap: item.quantity < item.product.stock
                        ? onIncrement
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '\$${item.subtotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: PosTheme.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: onRemove,
                    borderRadius: BorderRadius.circular(6),
                    child: const Padding(
                      padding: EdgeInsets.all(2),
                      child: Icon(
                        Icons.close_rounded,
                        size: 15,
                        color: PosTheme.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(7),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(7),
        child: Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            border: Border.all(color: PosTheme.line),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Icon(
            icon,
            size: 15,
            color: onTap == null ? PosTheme.muted : PosTheme.ink,
          ),
        ),
      ),
    );
  }
}

class _PaymentMethodChip extends StatelessWidget {
  const _PaymentMethodChip({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Material(
      color: selected ? primary.withValues(alpha: 0.1) : PosTheme.canvas,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? primary : PosTheme.line,
              width: selected ? 1.3 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                method.icon,
                size: 18,
                color: selected ? primary : const Color(0xFF555D6F),
              ),
              const SizedBox(height: 3),
              Text(
                method.label,
                style: TextStyle(
                  color: selected ? primary : PosTheme.ink,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final double value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final prefix = value < 0 ? '-' : '';
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(color: PosTheme.muted, fontSize: 13),
        ),
        const Spacer(),
        Text(
          '$prefix\$${value.abs().toStringAsFixed(2)}',
          style: TextStyle(
            color: valueColor ?? PosTheme.ink,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _EmptyCartState extends StatelessWidget {
  const _EmptyCartState();

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              size: 40,
              color: PosTheme.muted,
            ),
            const SizedBox(height: 12),
            Text(
              tr.cartEmpty,
              style: const TextStyle(
                color: PosTheme.ink,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              tr.tapProductToStart,
              textAlign: TextAlign.center,
              style: const TextStyle(color: PosTheme.muted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
