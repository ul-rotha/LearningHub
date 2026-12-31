// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Async product list backed by [ProductFakeApi].
/// Supports real-world loading, error, refresh, and CRUD states.

@ProviderFor(ProductList)
final productListProvider = ProductListProvider._();

/// Async product list backed by [ProductFakeApi].
/// Supports real-world loading, error, refresh, and CRUD states.
final class ProductListProvider
    extends $AsyncNotifierProvider<ProductList, List<Product>> {
  /// Async product list backed by [ProductFakeApi].
  /// Supports real-world loading, error, refresh, and CRUD states.
  ProductListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'productListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$productListHash();

  @$internal
  @override
  ProductList create() => ProductList();
}

String _$productListHash() => r'561f7c212d93f74f9c4879563e7fa427db5c064b';

/// Async product list backed by [ProductFakeApi].
/// Supports real-world loading, error, refresh, and CRUD states.

abstract class _$ProductList extends $AsyncNotifier<List<Product>> {
  FutureOr<List<Product>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Product>>, List<Product>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Product>>, List<Product>>,
              AsyncValue<List<Product>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Search text for the Products page.

@ProviderFor(ProductSearchQuery)
final productSearchQueryProvider = ProductSearchQueryProvider._();

/// Search text for the Products page.
final class ProductSearchQueryProvider
    extends $NotifierProvider<ProductSearchQuery, String> {
  /// Search text for the Products page.
  ProductSearchQueryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'productSearchQueryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$productSearchQueryHash();

  @$internal
  @override
  ProductSearchQuery create() => ProductSearchQuery();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$productSearchQueryHash() =>
    r'6fa336990244000a2e8bb7423523d9fd44445368';

/// Search text for the Products page.

abstract class _$ProductSearchQuery extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Selected category chip for the Products page.

@ProviderFor(ProductCategoryFilter)
final productCategoryFilterProvider = ProductCategoryFilterProvider._();

/// Selected category chip for the Products page.
final class ProductCategoryFilterProvider
    extends $NotifierProvider<ProductCategoryFilter, String> {
  /// Selected category chip for the Products page.
  ProductCategoryFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'productCategoryFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$productCategoryFilterHash();

  @$internal
  @override
  ProductCategoryFilter create() => ProductCategoryFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$productCategoryFilterHash() =>
    r'72cf6a4be26052b32d79bdd73a605bea84aa7e61';

/// Selected category chip for the Products page.

abstract class _$ProductCategoryFilter extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Returns products filtered by the current search text and category,
/// preserving loading and error states from [productListProvider].

@ProviderFor(filteredProductList)
final filteredProductListProvider = FilteredProductListProvider._();

/// Returns products filtered by the current search text and category,
/// preserving loading and error states from [productListProvider].

final class FilteredProductListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Product>>,
          AsyncValue<List<Product>>,
          AsyncValue<List<Product>>
        >
    with $Provider<AsyncValue<List<Product>>> {
  /// Returns products filtered by the current search text and category,
  /// preserving loading and error states from [productListProvider].
  FilteredProductListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredProductListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredProductListHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<Product>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<Product>> create(Ref ref) {
    return filteredProductList(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<Product>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<Product>>>(value),
    );
  }
}

String _$filteredProductListHash() =>
    r'1dd6e7aa76ca4ee309dfa0fe56f56721ff4cfab2';

/// Paginated product list for the Products page, backed by
/// [ProductFakeApi.getProductsPage].
///
/// Watches search/category filters and [productListProvider] so that changing
/// a filter or performing CRUD resets to page 1, while [loadMore] appends the
/// next page without refetching the ones already loaded.

@ProviderFor(ProductPagedList)
final productPagedListProvider = ProductPagedListProvider._();

/// Paginated product list for the Products page, backed by
/// [ProductFakeApi.getProductsPage].
///
/// Watches search/category filters and [productListProvider] so that changing
/// a filter or performing CRUD resets to page 1, while [loadMore] appends the
/// next page without refetching the ones already loaded.
final class ProductPagedListProvider
    extends $AsyncNotifierProvider<ProductPagedList, ProductPage> {
  /// Paginated product list for the Products page, backed by
  /// [ProductFakeApi.getProductsPage].
  ///
  /// Watches search/category filters and [productListProvider] so that changing
  /// a filter or performing CRUD resets to page 1, while [loadMore] appends the
  /// next page without refetching the ones already loaded.
  ProductPagedListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'productPagedListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$productPagedListHash();

  @$internal
  @override
  ProductPagedList create() => ProductPagedList();
}

String _$productPagedListHash() => r'4b6a6e138ef80f7293d2cad9b043f8689a7a1689';

/// Paginated product list for the Products page, backed by
/// [ProductFakeApi.getProductsPage].
///
/// Watches search/category filters and [productListProvider] so that changing
/// a filter or performing CRUD resets to page 1, while [loadMore] appends the
/// next page without refetching the ones already loaded.

abstract class _$ProductPagedList extends $AsyncNotifier<ProductPage> {
  FutureOr<ProductPage> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<ProductPage>, ProductPage>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ProductPage>, ProductPage>,
              AsyncValue<ProductPage>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
