import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/app_breakpoints.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/widgets/error_view.dart';
import '../products/logic/product_providers.dart';
import '../products/ui/widgets/product_list_skeleton.dart';
import 'models/product.dart';
import 'providers/pos_providers.dart';
import 'widgets/cart_panel.dart';
import 'widgets/checkout_dialog.dart';
import 'widgets/product_catalog_panel.dart';

/// Adaptive Point of Sale screen:
/// - Desktop & wide tablet (`>= 840px`): side-by-side catalog + persistent cart panel.
/// - Mobile & narrow tablet (`< 840px`): full-width catalog + sticky floating cart bar
///   that opens the cart in a modal bottom sheet.
class PosPage extends ConsumerWidget {
  const PosPage({super.key});

  void _handleAddProduct(BuildContext context, WidgetRef ref, Product product) {
    ref.read(cartProvider.notifier).addProduct(product);
  }

  Future<void> _handleCheckout(
    BuildContext context, {
    bool closeSheetFirst = false,
  }) async {
    if (closeSheetFirst && Navigator.canPop(context)) {
      Navigator.pop(context);
    }

    final order = await showCheckoutDialog(context);
    if (order == null || !context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Order ${order.orderNumber} paid (\$${order.total.toStringAsFixed(2)}) via ${order.paymentMethod.label}.',
          ),
          backgroundColor: const Color(0xFF16A34A),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  void _openMobileCartSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        // Keyboard overlays the UI; size the sheet from the full screen height
        // instead of shrinking it by viewInsets.
        final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.86;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: CartPanel(
            isModalSheet: true,
            onCheckout: () => _handleCheckout(context, closeSheetFirst: true),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final productsAsync = ref.watch(productListProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isSplitView = constraints.maxWidth >= AppBreakpoints.posSplitView;

        if (productsAsync.isLoading) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: ProductListSkeleton(isWide: isSplitView),
          );
        }

        if (productsAsync.hasError) {
          return ErrorView(
            title: context.tr.failedToLoadProducts,
            message: productsAsync.error.toString(),
            retryLabel: context.tr.retry,
            onRetry: () => ref.read(productListProvider.notifier).refresh(),
          );
        }

        if (isSplitView) {
          final cartWidth = constraints.maxWidth >= 1200 ? 380.0 : 330.0;
          return Row(
            children: [
              Expanded(
                child: ProductCatalogPanel(
                  onAddProduct: (p) => _handleAddProduct(context, ref, p),
                ),
              ),
              SizedBox(
                width: cartWidth,
                child: CartPanel(onCheckout: () => _handleCheckout(context)),
              ),
            ],
          );
        }

        // Mobile / narrow tablet layout with floating cart bar
        return Stack(
          children: [
            ProductCatalogPanel(
              onAddProduct: (p) => _handleAddProduct(context, ref, p),
            ),
            if (!cart.isEmpty)
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: SafeArea(
                  top: false,
                  child: Material(
                    color: Theme.of(context).colorScheme.primary,
                    elevation: 6,
                    shadowColor: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () => _openMobileCartSheet(context),
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${cart.itemCount}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                context.tr.viewCart,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '\$${cart.total.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
