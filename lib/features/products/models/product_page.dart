import 'package:flutter/foundation.dart';

import '../../pos/models/product.dart';

/// A single page (or accumulated set of pages) of products returned by
/// `ProductFakeApi.getProductsPage`.
@immutable
class ProductPage {
  const ProductPage({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  /// Products loaded so far (page 1, or page 1..N when scrolling).
  final List<Product> items;

  /// Last loaded 1-based page number.
  final int page;
  final int pageSize;

  /// Total number of products matching the current filter on the fake API.
  final int total;
  final bool isLoadingMore;
  final Object? loadMoreError;

  int get totalPages => total == 0 ? 0 : (total / pageSize).ceil();

  bool get hasMore => items.length < total;

  ProductPage copyWith({
    List<Product>? items,
    int? page,
    int? pageSize,
    int? total,
    bool? isLoadingMore,
    Object? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return ProductPage(
      items: items ?? this.items,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      total: total ?? this.total,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: clearLoadMoreError
          ? null
          : loadMoreError ?? this.loadMoreError,
    );
  }
}
