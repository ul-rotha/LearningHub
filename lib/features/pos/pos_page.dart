import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/app_breakpoints.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/settings/table_management_provider.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/skeleton_box.dart';
import '../products/logic/product_providers.dart';
import 'models/product.dart';
import 'models/table.dart';
import 'providers/pos_providers.dart';
import 'providers/table_providers.dart';
import 'widgets/cart_panel.dart';
import 'widgets/checkout_dialog.dart';
import 'widgets/product_catalog_panel.dart';

class PosPage extends ConsumerStatefulWidget {
  const PosPage({super.key});

  @override
  ConsumerState<PosPage> createState() => _PosPageState();
}

class _PosPageState extends ConsumerState<PosPage> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _handleAddProduct(BuildContext context, WidgetRef ref, Product product) {
    ref.read(cartProvider.notifier).addProduct(product);
  }

  Future<void> _handleCheckout(BuildContext context, {bool closeSheetFirst = false}) async {
    if (closeSheetFirst && Navigator.canPop(context)) {
      Navigator.pop(context);
    }

    final order = await showCheckoutDialog(context);
    if (order == null || !context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Order ${order.orderNumber} paid (\$${order.total.toStringAsFixed(2)}) via ${order.paymentMethod.label}.'),
          backgroundColor: const Color(0xFF16A34A),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );

    ref.read(cartProvider.notifier).clear();
    ref.read(selectedTableProvider.notifier).select(null);
    if (ref.read(tableManagementEnabledProvider)) {
      _tabController.animateTo(0);
    }
  }

  void _openMobileCartSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.86;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: CartPanel(isModalSheet: true, onCheckout: () => _handleCheckout(context, closeSheetFirst: true)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final cart = ref.watch(cartProvider);
    final productsAsync = ref.watch(productListProvider);
    final tableManagementEnabled = ref.watch(tableManagementEnabledProvider);

    if (!tableManagementEnabled) {
      return _buildMenu(context, ref, cart, productsAsync);
    }

    return Column(
      children: [
        TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Tables'),
            Tab(text: 'Menu'),
          ],
        ),
        Expanded(
          child: IndexedStack(
            index: _tabController.index,
            children: [
              _TableSelectionView(
                onSelect: (t) {
                  ref.read(selectedTableProvider.notifier).select(t);
                  setState(() => _tabController.animateTo(1));
                },
              ),
              _buildMenu(context, ref, cart, productsAsync),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMenu(BuildContext context, WidgetRef ref, CartState cart, AsyncValue productsAsync) {
    if (productsAsync.isLoading) {
      return Padding(padding: const EdgeInsets.all(16), child: const LineListSkeleton());
    }
    if (productsAsync.hasError) {
      return ErrorView(
        title: context.tr.failedToLoadProducts,
        message: productsAsync.error.toString(),
        retryLabel: context.tr.retry,
        onRetry: () => ref.read(productListProvider.notifier).refresh(),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSplitView = constraints.maxWidth >= AppBreakpoints.posSplitView;
        if (isSplitView) {
          final cartWidth = constraints.maxWidth >= 1200 ? 380.0 : 330.0;
          return Row(
            children: [
              Expanded(child: ProductCatalogPanel(onAddProduct: (p) => _handleAddProduct(context, ref, p))),
              SizedBox(
                width: cartWidth,
                child: CartPanel(onCheckout: () => _handleCheckout(context)),
              ),
            ],
          );
        }
        return Stack(
          children: [
            ProductCatalogPanel(onAddProduct: (p) => _handleAddProduct(context, ref, p)),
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
                    shadowColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () => _openMobileCartSheet(context),
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                              child: Text(
                                '${cart.itemCount}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                context.tr.viewCart,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                              ),
                            ),
                            const SizedBox(width: 8),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '\$${cart.total.toStringAsFixed(2)}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 14),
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

class _TableSelectionView extends StatelessWidget {
  final void Function(TableInfo) onSelect;
  const _TableSelectionView({required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final tables = ref.watch(tablesProvider);
        final selected = ref.watch(selectedTableProvider);
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Select Table', style: Theme.of(context).textTheme.headlineSmall),
                  const Spacer(),
                  if (selected != null) Chip(avatar: const Icon(Icons.check, size: 16), label: Text('Selected: ${selected.label}')),
                ],
              ),
              const SizedBox(height: 8),
              Row(children: [_legend(Colors.green, 'Available'), const SizedBox(width: 16), _legend(Colors.grey, 'Occupied')]),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 160,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1,
                  ),
                  itemCount: tables.length,
                  itemBuilder: (context, i) {
                    final t = tables[i];
                    final isSel = selected?.id == t.id;
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: t.occupied
                          ? null
                          : () async {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Check in?'),
                                  content: Text('Do you want to check in to ${t.label}?'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                    FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Check in')),
                                  ],
                                ),
                              );
                              if (ok == true) onSelect(t);
                            },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        decoration: BoxDecoration(
                          color: t.occupied ? Colors.grey.shade200 : (isSel ? Theme.of(context).colorScheme.primaryContainer : Colors.white),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSel ? Theme.of(context).colorScheme.primary : (t.occupied ? Colors.grey.shade300 : Colors.grey.shade200),
                            width: isSel ? 2 : 1,
                          ),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2))],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.table_restaurant_rounded, size: 36, color: t.occupied ? Colors.grey : Theme.of(context).colorScheme.primary),
                            const SizedBox(height: 8),
                            Text(t.label, style: const TextStyle(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text('${t.seats} seats', style: Theme.of(context).textTheme.bodySmall),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: (t.occupied ? Colors.grey : Colors.green).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                t.occupied ? 'Occupied' : 'Available',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.occupied ? Colors.grey.shade700 : Colors.green.shade700),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

Widget _legend(Color color, String label) {
  return Row(
    children: [
      Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(fontSize: 12)),
    ],
  );
}
