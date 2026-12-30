import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/config/api_exception.dart';
import '../../pos/data/sample_products.dart';
import '../../pos/models/product.dart';
import '../models/product_mod.dart';
import '../models/product_page.dart';

/// Simple static fake API that behaves like a real REST backend.
///
/// Replace these methods with `http` calls using [ApiEndpoints] when your
/// real `HubApi` endpoints are ready.
class ProductFakeApi {
  ProductFakeApi._();

  static const Duration latency = Duration(milliseconds: 400);
  static const int defaultPageSize = 100;
  static final List<Product> _items = _generateItems();

  static List<Product> _generateItems() {
    final cats = ['Coffee', 'Tea', 'Bakery', 'Meals', 'Cold Drinks'];
    final icons = [Icons.coffee_rounded, Icons.local_cafe_rounded, Icons.cake_rounded, Icons.lunch_dining_rounded, Icons.local_drink_rounded];
    final colors = [const Color(0xFF6D4C41), const Color(0xFF43A047), const Color(0xFFF59E0B), const Color(0xFFEF6C00), const Color(0xFF0288D1)];
    final list = <Product>[];
    for (var i = 1; i <= 1000; i++) {
      final c = i % cats.length;
      list.add(Product(
        id: 'p$i',
        sku: '${cats[c].substring(0, 3).toUpperCase()}-${i.toString().padLeft(4, '0')}',
        name: '${cats[c]} Item $i',
        category: cats[c],
        price: (2.0 + (i % 10) * 0.75),
        stock: (i * 3) % 60,
        accentColor: colors[c],
        icon: icons[c],
      ));
    }
    return list;
  }
  static int _nextId = 2000;

  /// Simulates `GET` [ApiEndpoints.products] without pagination.
  static Future<List<Product>> getProducts() async {
    await Future<void>.delayed(latency);
    return List<Product>.unmodifiable(_items);
  }

  /// Simulates `GET /api/products?page=&pageSize=&query=&category=`.
  ///
  /// Filtering and slicing happen on the "server" side so the UI only receives
  /// the requested page plus the total number of matching products.
  static Future<ProductPage> getProductsPage({
    int page = 1,
    int pageSize = defaultPageSize,
    String query = '',
    String category = kAllCategory,
  }) async {
    await Future<void>.delayed(latency);

    final size = pageSize < 1 ? defaultPageSize : pageSize;
    final matches = filterProducts(_items, query: query, category: category);
    final total = matches.length;
    final totalPages = total == 0 ? 0 : (total / size).ceil();
    final safePage = page < 1
        ? 1
        : totalPages == 0
        ? 1
        : math.min(page, totalPages);
    final start = (safePage - 1) * size;
    final end = math.min(start + size, total);

    return ProductPage(
      items: List<Product>.unmodifiable(matches.sublist(start, end)),
      page: safePage,
      pageSize: size,
      total: total,
    );
  }

  /// Applies the same search/category filtering as the Products page API.
  static List<Product> filterProducts(
    Iterable<Product> source, {
    String query = '',
    String category = kAllCategory,
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    return source
        .where((product) {
          if (category != kAllCategory && product.category != category) {
            return false;
          }
          if (normalizedQuery.isEmpty) return true;
          return product.name.toLowerCase().contains(normalizedQuery) ||
              product.sku.toLowerCase().contains(normalizedQuery) ||
              product.category.toLowerCase().contains(normalizedQuery);
        })
        .toList(growable: false);
  }

  /// Simulates `POST` [ApiEndpoints.products].
  static Future<Product> createProduct(ProductMod mod) async {
    await Future<void>.delayed(latency);

    final sku = mod.sku.trim().toUpperCase();
    final duplicate = _items.any((p) => p.sku.toUpperCase() == sku);
    if (duplicate) {
      throw ApiException('SKU "$sku" already exists.', statusCode: 409);
    }

    _nextId += 1;
    final created = mod.toProduct('p$_nextId');
    _items.insert(0, created);
    return created;
  }

  /// Simulates `PUT` [ApiEndpoints.productById].
  static Future<Product> updateProduct(String id, ProductMod mod) async {
    await Future<void>.delayed(latency);

    final index = _items.indexWhere((p) => p.id == id);
    if (index == -1) {
      throw const ApiException('Product not found.', statusCode: 404);
    }

    final sku = mod.sku.trim().toUpperCase();
    final duplicate = _items.any(
      (p) => p.id != id && p.sku.toUpperCase() == sku,
    );
    if (duplicate) {
      throw ApiException('SKU "$sku" already exists.', statusCode: 409);
    }

    final updated = mod.toProduct(id);
    _items[index] = updated;
    return updated;
  }

  /// Simulates `DELETE` [ApiEndpoints.productById].
  static Future<void> deleteProduct(String id) async {
    await Future<void>.delayed(latency);

    final index = _items.indexWhere((p) => p.id == id);
    if (index == -1) {
      throw const ApiException('Product not found.', statusCode: 404);
    }

    _items.removeAt(index);
  }
}
