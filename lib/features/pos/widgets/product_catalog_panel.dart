import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/catalog_columns_provider.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/pos_theme.dart';
import '../../../core/utils/debouncer.dart';
import '../data/sample_products.dart';
import '../models/product.dart';
import '../providers/pos_providers.dart';
import 'product_grid_item.dart';

/// Displays searchable, category-filtered product catalog grid.
class ProductCatalogPanel extends ConsumerStatefulWidget {
  const ProductCatalogPanel({super.key, required this.onAddProduct});

  final ValueChanged<Product> onAddProduct;

  @override
  ConsumerState<ProductCatalogPanel> createState() => _ProductCatalogPanelState();
}

class _ProductCatalogPanelState extends ConsumerState<ProductCatalogPanel> {
  final _searchController = TextEditingController();
  final _searchDebouncer = Debouncer();

  @override
  void dispose() {
    _searchDebouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(filteredProductsProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final columnsOption = ref.watch(catalogColumnsProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Bound the search/category header so a soft keyboard on short screens
        // cannot push the catalog column into overflow.
        final headerMaxHeight = (constraints.maxHeight * 0.5).clamp(0.0, 132.0);
        return Column(
          children: [
            // Search & category filter bar
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: headerMaxHeight),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          setState(() {});
                          _searchDebouncer.run(() {
                            ref.read(searchQueryProvider.notifier).update(value);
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
                                    ref.read(searchQueryProvider.notifier).clear();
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
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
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
                              onSelected: (_) => ref.read(selectedCategoryProvider.notifier).select(category),
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : PosTheme.ink,
                                fontSize: 13,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              ),
                              selectedColor: Theme.of(context).colorScheme.primary,
                              backgroundColor: Colors.white,
                              side: BorderSide(color: isSelected ? Theme.of(context).colorScheme.primary : PosTheme.line),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Responsive product grid
            Expanded(
              child: products.isEmpty
                  ? const _EmptyCatalogView()
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = columnsOption.resolve(constraints.maxWidth);
                        final aspectRatio = columns >= 5 ? 0.82 : 0.90;

                        return GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: aspectRatio,
                          ),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final product = products[index];
                            return ProductGridItem(
                              product: product,
                              onTap: () => widget.onAddProduct(product),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _EmptyCatalogView extends StatelessWidget {
  const _EmptyCatalogView();

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off_rounded, size: 42, color: PosTheme.muted),
            const SizedBox(height: 12),
            Text(
              tr.noMatchingProducts,
              style: const TextStyle(color: PosTheme.ink, fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(tr.tryAnotherKeyword, style: const TextStyle(color: PosTheme.muted, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
