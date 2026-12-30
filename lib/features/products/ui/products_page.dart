import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/app_breakpoints.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/pos_theme.dart';
import '../../../core/utils/debouncer.dart';
import '../../../core/widgets/error_view.dart';
import '../../pos/data/sample_products.dart';
import '../../pos/models/product.dart';
import '../logic/product_providers.dart';
import '../models/product_page.dart';
import 'widgets/product_delete_dialog.dart';
import 'widgets/product_form_dialog.dart';
import 'widgets/product_list_skeleton.dart';

/// Pure UI screen for managing products (Create, Read, Update, Delete).
///
/// All state and mutations live in `lib/features/products/logic/`.
class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key});

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  final _searchController = TextEditingController();
  final _searchDebouncer = Debouncer();
  final _scrollController = ScrollController();
  bool _isLoadingMore = false;
  String? _deletingProductId;

  @override
  void dispose() {
    _scrollController.dispose();
    _searchDebouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Triggers [ProductPagedList.loadMore] when the user nears the bottom.
  bool _onScrollNotification(ScrollNotification notification) {
    if (notification is! ScrollUpdateNotification && notification is! ScrollMetricsNotification) {
      return false;
    }
    final metrics = notification.metrics;
    if (metrics.axis != Axis.vertical) return false;
    if (metrics.maxScrollExtent > 0 && metrics.extentAfter < 320 && !_isLoadingMore) {
      final page = ref.read(productPagedListProvider).value;
      if (page == null || page.isLoadingMore || !page.hasMore) return false;
      _isLoadingMore = true;
      ref.read(productPagedListProvider.notifier).loadMore().whenComplete(() => _isLoadingMore = false);
    }
    return false;
  }

  /// On tall screens the first page may not fill the viewport, so there is no
  /// scroll event to trigger loading the next page.
  void _loadMoreIfNotScrollable() {
    final page = ref.read(productPagedListProvider).value;
    if (page == null || page.isLoadingMore || !page.hasMore || _isLoadingMore) return;
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.maxScrollExtent <= 0) {
      _isLoadingMore = true;
      ref.read(productPagedListProvider.notifier).loadMore().whenComplete(() => _isLoadingMore = false);
    }
  }

  void _loadMore() {
    if (_isLoadingMore) return;
    final page = ref.read(productPagedListProvider).value;
    if (page == null || page.isLoadingMore || !page.hasMore) return;
    _isLoadingMore = true;
    ref.read(productPagedListProvider.notifier).loadMore().whenComplete(() => _isLoadingMore = false);
  }

  Future<void> _openCreateDialog() async {
    await showProductFormDialog(context);
  }

  Future<void> _openEditDialog(Product product) async {
    await showProductFormDialog(context, existing: product);
  }

  Future<void> _confirmDelete(Product product) async {
    final confirmed = await showProductDeleteDialog(context, product: product);
    if (!confirmed || !mounted) return;

    setState(() => _deletingProductId = product.id);
    final error = await ref.read(productListProvider.notifier).deleteProduct(product.id);
    if (!mounted) return;

    setState(() => _deletingProductId = null);
    if (error != null) return;
    ref.read(productPagedListProvider.notifier).removeProduct(product.id);
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productPagedListProvider);
    final selectedCategory = ref.watch(productCategoryFilterProvider);
    final isWide = MediaQuery.sizeOf(context).width >= AppBreakpoints.posSplitView;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header toolbar (search + Add Product button)
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {});
                    _searchDebouncer.run(() {
                      ref.read(productSearchQueryProvider.notifier).update(value);
                    });
                  },
                  decoration: InputDecoration(
                    hintText: context.tr.searchProductsHint,
                    hintStyle: const TextStyle(color: PosTheme.muted, fontSize: 14),
                    prefixIcon: const Icon(Icons.search_rounded, color: PosTheme.muted, size: 20),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: context.tr.clearSearch,
                            onPressed: () {
                              _searchDebouncer.cancel();
                              _searchController.clear();
                              ref.read(productSearchQueryProvider.notifier).clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: PosTheme.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: PosTheme.line),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Refresh products',
                onPressed: productsAsync.isLoading ? null : () {
                    ref.read(productListProvider.notifier).refresh();
                    ref.read(productPagedListProvider.notifier).refresh();
                  },
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: PosTheme.line),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: productsAsync.isLoading
                    ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).colorScheme.primary))
                    : const Icon(Icons.refresh_rounded, color: PosTheme.ink),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: _openCreateDialog,
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.add_rounded, size: 19),
                label: Text(isWide ? context.tr.addProduct : context.tr.addShort),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Category filter chips
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: kProductCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = kProductCategories[index];
                final isSelected = category == selectedCategory;
                return ChoiceChip(
                  label: Text(category == kAllCategory ? context.tr.allCategory : category),
                  selected: isSelected,
                  showCheckmark: false,
                  onSelected: (_) => ref.read(productCategoryFilterProvider.notifier).select(category),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : PosTheme.ink,
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                  selectedColor: Theme.of(context).colorScheme.primary,
                  backgroundColor: Colors.white,
                  side: BorderSide(color: isSelected ? Theme.of(context).colorScheme.primary : PosTheme.line),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          // Product list / table with real-world async states
          Expanded(
            child: productsAsync.when(
              skipLoadingOnRefresh: false,
              skipLoadingOnReload: false,
              loading: () => ProductListSkeleton(isWide: isWide),
              error: (error, _) => ErrorView(
                title: context.tr.failedToLoadProducts,
                message: error.toString(),
                retryLabel: context.tr.retry,
                onRetry: () => ref.read(productListProvider.notifier).refresh(),
              ),
              data: (page) {
                WidgetsBinding.instance.addPostFrameCallback((_) => _loadMoreIfNotScrollable());
                return page.items.isEmpty
                    ? const _EmptyProductsView()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: isWide
                                ? _ProductsTableView(
                                    products: page.items,
                                    deletingProductId: _deletingProductId,
                                    scrollController: _scrollController,
                                    onScrollNotification: _onScrollNotification,
                                    onEdit: _openEditDialog,
                                    onDelete: _confirmDelete,
                                  )
                                : _ProductsCardListView(
                                    products: page.items,
                                    deletingProductId: _deletingProductId,
                                    scrollController: _scrollController,
                                    onScrollNotification: _onScrollNotification,
                                    onEdit: _openEditDialog,
                                    onDelete: _confirmDelete,
                                  ),
                          ),
                          _PaginationFooter(page: page, onLoadMore: _loadMore),
                        ],
                      );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductsTableView extends StatelessWidget {
  const _ProductsTableView({
    required this.products,
    required this.deletingProductId,
    required this.scrollController,
    required this.onScrollNotification,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Product> products;
  final String? deletingProductId;
  final ScrollController scrollController;
  final NotificationListenerCallback<ScrollNotification> onScrollNotification;
  final ValueChanged<Product> onEdit;
  final ValueChanged<Product> onDelete;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: onScrollNotification,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: PosTheme.line),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SingleChildScrollView(
            controller: scrollController,
            child: SizedBox(
              width: double.infinity,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(PosTheme.canvas),
                columnSpacing: 20,
                horizontalMargin: 18,
                columns: [
                  DataColumn(label: Text(context.tr.productName)),
                  DataColumn(label: Text(context.tr.sku)),
                  DataColumn(label: Text(context.tr.category)),
                  DataColumn(label: Text(context.tr.price), numeric: true),
                  DataColumn(label: Text(context.tr.stockQty), numeric: true),
                  DataColumn(label: Text(context.tr.actions)),
                ],
                rows: [
                  for (final product in products)
                    DataRow(
                      cells: [
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ProductIconBadge(product: product),
                              const SizedBox(width: 10),
                              Text(
                                product.name,
                                style: const TextStyle(color: PosTheme.ink, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        DataCell(Text(product.sku, style: const TextStyle(color: PosTheme.muted))),
                        DataCell(Text(product.category)),
                        DataCell(Text('\$${product.price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600))),
                        DataCell(_StockPill(product: product)),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Edit ${product.name}',
                                onPressed: deletingProductId == product.id ? null : () => onEdit(product),
                                icon: Icon(Icons.edit_outlined, size: 19, color: Theme.of(context).colorScheme.primary),
                              ),
                              IconButton(
                                tooltip: 'Delete ${product.name}',
                                onPressed: deletingProductId == product.id ? null : () => onDelete(product),
                                icon: deletingProductId == product.id
                                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFDC2626)))
                                    : const Icon(Icons.delete_outline_rounded, size: 19, color: Color(0xFFDC2626)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductsCardListView extends StatelessWidget {
  const _ProductsCardListView({
    required this.products,
    required this.deletingProductId,
    required this.scrollController,
    required this.onScrollNotification,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Product> products;
  final String? deletingProductId;
  final ScrollController scrollController;
  final NotificationListenerCallback<ScrollNotification> onScrollNotification;
  final ValueChanged<Product> onEdit;
  final ValueChanged<Product> onDelete;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: onScrollNotification,
      child: ListView.separated(
        controller: scrollController,
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final product = products[index];
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: PosTheme.line),
            ),
            child: Row(
              children: [
                _ProductIconBadge(product: product, size: 42),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: PosTheme.ink, fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text('${product.sku} • ${product.category}', style: const TextStyle(color: PosTheme.muted, fontSize: 12)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            '\$${product.price.toStringAsFixed(2)}',
                            style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(width: 10),
                          _StockPill(product: product),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit ${product.name}',
                  onPressed: deletingProductId == product.id ? null : () => onEdit(product),
                  icon: Icon(Icons.edit_outlined, size: 19, color: Theme.of(context).colorScheme.primary),
                ),
                IconButton(
                  tooltip: 'Delete ${product.name}',
                  onPressed: deletingProductId == product.id ? null : () => onDelete(product),
                  icon: deletingProductId == product.id
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFDC2626)))
                      : const Icon(Icons.delete_outline_rounded, size: 19, color: Color(0xFFDC2626)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({required this.page, required this.onLoadMore});

  final ProductPage page;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (page.isLoadingMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).colorScheme.primary)),
            const SizedBox(width: 8),
            Text(context.tr.loadingMore, style: const TextStyle(color: PosTheme.muted, fontSize: 12)),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            page.hasMore ? context.tr.showingProducts(page.items.length, page.total) : context.tr.allProductsLoaded(page.total),
            style: const TextStyle(color: PosTheme.muted, fontSize: 12),
          ),
          if (page.hasMore) ...[
            const SizedBox(width: 12),
            if (page.loadMoreError != null) ...[
              Text(context.tr.failedToLoadMore, style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 12)),
              const SizedBox(width: 8),
            ],
            OutlinedButton(
              onPressed: onLoadMore,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                side: const BorderSide(color: PosTheme.line),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
              ),
              child: Text(context.tr.loadMore),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProductIconBadge extends StatelessWidget {
  const _ProductIconBadge({required this.product, this.size = 34});

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: product.accentColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(9)),
      child: Icon(product.icon, color: product.accentColor, size: size * 0.52),
    );
  }
}

class _StockPill extends StatelessWidget {
  const _StockPill({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = product.isOutOfStock
        ? ('Out', const Color(0xFFFEE2E2), const Color(0xFFB91C1C))
        : product.isLowStock
        ? ('Low (${product.stock})', const Color(0xFFFEF3C7), const Color(0xFFB45309))
        : ('${product.stock}', const Color(0xFFDCFCE7), const Color(0xFF15803D));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _EmptyProductsView extends StatelessWidget {
  const _EmptyProductsView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.inventory_2_outlined, size: 42, color: PosTheme.muted),
          const SizedBox(height: 12),
          Text(
            context.tr.noProductsFound,
            style: const TextStyle(color: PosTheme.ink, fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(context.tr.tryAnotherKeyword, style: const TextStyle(color: PosTheme.muted, fontSize: 13)),
        ],
      ),
    );
  }
}
