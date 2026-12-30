import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/api_exception.dart';
import '../../pos/data/sample_products.dart';
import '../../pos/models/product.dart';
import '../models/product_mod.dart';
import '../models/product_page.dart';
import 'product_fake_api.dart';

part 'product_providers.g.dart';

/// Async product list backed by [ProductFakeApi].
/// Supports real-world loading, error, refresh, and CRUD states.
@riverpod
class ProductList extends _$ProductList {
  @override
  Future<List<Product>> build() async {
    return ProductFakeApi.getProducts();
  }

  /// Re-fetches all products from the fake API.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(ProductFakeApi.getProducts);
  }

  /// Sends `POST /api/products` and refreshes state on success.
  /// Returns an error message on failure, or `null` when saved.
  Future<String?> createProduct(ProductMod mod) async {
    try {
      final created = await ProductFakeApi.createProduct(mod);
      final current = state.value ?? const <Product>[];
      state = AsyncData([created, ...current]);
      try {
        ref.read(productPagedListProvider.notifier).prependProduct(created);
      } catch (_) {}
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to create product. Please try again.';
    }
  }

  /// Sends `PUT /api/products/{id}` and updates state on success.
  /// Returns an error message on failure, or `null` when saved.
  Future<String?> updateProduct(String id, ProductMod mod) async {
    try {
      final updated = await ProductFakeApi.updateProduct(id, mod);
      final current = state.value ?? const <Product>[];
      state = AsyncData([for (final item in current) item.id == id ? updated : item]);
      try {
        ref.read(productPagedListProvider.notifier).updateProductInPage(updated);
      } catch (_) {}
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to update product. Please try again.';
    }
  }

  /// Sends `DELETE /api/products/{id}` and removes it from state on success.
  /// Returns an error message on failure, or `null` when deleted.
  Future<String?> deleteProduct(String id) async {
    try {
      await ProductFakeApi.deleteProduct(id);
      final current = state.value ?? const <Product>[];
      state = AsyncData(current.where((p) => p.id != id).toList(growable: false));
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to delete product. Please try again.';
    }
  }
}

/// Search text for the Products page.
@riverpod
class ProductSearchQuery extends _$ProductSearchQuery {
  @override
  String build() => '';

  void update(String query) => state = query;

  void clear() => state = '';
}

/// Selected category chip for the Products page.
@riverpod
class ProductCategoryFilter extends _$ProductCategoryFilter {
  @override
  String build() => kAllCategory;

  void select(String category) => state = category;
}

/// Returns products filtered by the current search text and category,
/// preserving loading and error states from [productListProvider].
@riverpod
AsyncValue<List<Product>> filteredProductList(Ref ref) {
  final productsAsync = ref.watch(productListProvider);
  final category = ref.watch(productCategoryFilterProvider);
  final query = ref.watch(productSearchQueryProvider);

  return productsAsync.whenData((products) => ProductFakeApi.filterProducts(products, query: query, category: category));
}

/// Paginated product list for the Products page, backed by
/// [ProductFakeApi.getProductsPage].
///
/// Watches search/category filters and [productListProvider] so that changing
/// a filter or performing CRUD resets to page 1, while [loadMore] appends the
/// next page without refetching the ones already loaded.
@riverpod
class ProductPagedList extends _$ProductPagedList {
  static const int pageSize = ProductFakeApi.defaultPageSize;
  bool _loadingMore = false;

  @override
  Future<ProductPage> build() async {
    // Re-run from page 1 whenever filters change.
    final query = ref.watch(productSearchQueryProvider);
    final category = ref.watch(productCategoryFilterProvider);

    return ProductFakeApi.getProductsPage(page: 1, pageSize: pageSize, query: query, category: category);
  }

  /// Re-fetches page 1 from the API.
  Future<void> refresh() async {
    final query = ref.read(productSearchQueryProvider);
    final category = ref.read(productCategoryFilterProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ProductFakeApi.getProductsPage(page: 1, pageSize: pageSize, query: query, category: category));
  }
  void removeProduct(String id) {
    final current = state.value;
    if (current == null) return;
    final items = current.items.where((p) => p.id != id).toList(growable: false);
    state = AsyncData(current.copyWith(items: items, total: (current.total - 1).clamp(0, current.total)));
  }

  void prependProduct(Product product) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(items: [product, ...current.items], total: current.total + 1));
  }

  void updateProductInPage(Product product) {
    final current = state.value;
    if (current == null) return;
    final items = [for (final p in current.items) p.id == product.id ? product : p];
    state = AsyncData(current.copyWith(items: items));
  }

  /// Fetches and appends the next page for infinite scrolling.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || _loadingMore || current.isLoadingMore || !current.hasMore) return;
    _loadingMore = true;

    final query = ref.read(productSearchQueryProvider);
    final category = ref.read(productCategoryFilterProvider);
    final nextPage = current.page + 1;

    state = AsyncData(current.copyWith(isLoadingMore: true, clearLoadMoreError: true));

    final result = await AsyncValue.guard(() => ProductFakeApi.getProductsPage(page: nextPage, pageSize: pageSize, query: query, category: category));

    if (!ref.mounted) {
      _loadingMore = false;
      return;
    }
    final latest = state.value;
    if (latest == null ||
        ref.read(productSearchQueryProvider) != query ||
        ref.read(productCategoryFilterProvider) != category ||
        ref.read(productListProvider).hasValue == false) {
      _loadingMore = false;
      return;
    }

    result.when(
      loading: () {},
      data: (next) => state = AsyncData(ProductPage(items: [...latest.items, ...next.items], page: next.page, pageSize: pageSize, total: next.total)),
      error: (error, _) => state = AsyncData(latest.copyWith(isLoadingMore: false, loadMoreError: error)),
    );
    _loadingMore = false;
  }
}
