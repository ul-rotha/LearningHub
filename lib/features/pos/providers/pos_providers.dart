import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../products/logic/product_providers.dart';
import '../data/sample_products.dart';
import '../models/cart_item.dart';
import '../models/pos_order.dart';
import '../models/product.dart';

/// Standard sales tax rate (10%).
const double kPosTaxRate = 0.10;

/// Active Point of Sale cart state.
@immutable
class CartState {
  const CartState({
    this.items = const [],
    this.discountPercent = 0,
    this.paymentMethod = PaymentMethod.cash,
  });

  final List<CartItem> items;
  final double discountPercent;
  final PaymentMethod paymentMethod;

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.subtotal);

  double get discountAmount => subtotal * (discountPercent / 100);

  double get taxableAmount => (subtotal - discountAmount).clamp(0.0, double.infinity);

  double get tax => taxableAmount * kPosTaxRate;

  double get total => taxableAmount + tax;

  bool get isEmpty => items.isEmpty;

  CartState copyWith({
    List<CartItem>? items,
    double? discountPercent,
    PaymentMethod? paymentMethod,
  }) {
    return CartState(
      items: items ?? this.items,
      discountPercent: discountPercent ?? this.discountPercent,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}

class CartNotifier extends Notifier<CartState> {
  @override
  CartState build() => const CartState();

  /// Adds one unit of [product] if stock allows. Returns `false` if blocked.
  bool addProduct(Product product) {
    if (product.isOutOfStock) return false;

    final existingIndex = state.items.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (existingIndex == -1) {
      state = state.copyWith(
        items: [...state.items, CartItem(product: product, quantity: 1)],
      );
      return true;
    }

    final existing = state.items[existingIndex];
    if (existing.quantity >= product.stock) return false;

    final updated = [...state.items];
    updated[existingIndex] = existing.copyWith(quantity: existing.quantity + 1);
    state = state.copyWith(items: updated);
    return true;
  }

  void increment(String productId) {
    final updated = <CartItem>[];
    for (final item in state.items) {
      if (item.product.id == productId) {
        final nextQty = item.quantity + 1;
        if (nextQty <= item.product.stock) {
          updated.add(item.copyWith(quantity: nextQty));
        } else {
          updated.add(item);
        }
      } else {
        updated.add(item);
      }
    }
    state = state.copyWith(items: updated);
  }

  void decrement(String productId) {
    final updated = <CartItem>[];
    for (final item in state.items) {
      if (item.product.id == productId) {
        final nextQty = item.quantity - 1;
        if (nextQty > 0) {
          updated.add(item.copyWith(quantity: nextQty));
        }
      } else {
        updated.add(item);
      }
    }
    state = state.copyWith(items: updated);
  }

  void remove(String productId) {
    state = state.copyWith(
      items: state.items
          .where((item) => item.product.id != productId)
          .toList(growable: false),
    );
  }

  void setPaymentMethod(PaymentMethod method) {
    state = state.copyWith(paymentMethod: method);
  }

  void setDiscountPercent(double percent) {
    state = state.copyWith(discountPercent: percent.clamp(0, 100));
  }

  void clear() {
    state = const CartState();
  }
}

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String value) => state = value;

  void clear() => state = '';
}

class SelectedCategoryNotifier extends Notifier<String> {
  @override
  String build() => kAllCategory;

  void select(String category) => state = category;
}

class CompletedOrdersNotifier extends Notifier<List<PosOrder>> {
  @override
  List<PosOrder> build() => const [];

  PosOrder recordOrder({
    required CartState cart,
    required double amountPaid,
  }) {
    final orderSeq = state.length + 1001;
    final order = PosOrder(
      orderNumber: 'ORD-$orderSeq',
      items: List.unmodifiable(cart.items),
      subtotal: cart.subtotal,
      tax: cart.tax,
      discount: cart.discountAmount,
      total: cart.total,
      paymentMethod: cart.paymentMethod,
      amountPaid: amountPaid,
      change: (amountPaid - cart.total).clamp(0.0, double.infinity),
      createdAt: DateTime.now(),
    );
    state = [order, ...state];
    return order;
  }
}

/// Reads the shared live product catalog managed by Product CRUD.
final productsProvider = Provider<List<Product>>((ref) {
  return ref.watch(productListProvider).value ?? const [];
});

final cartProvider = NotifierProvider<CartNotifier, CartState>(
  CartNotifier.new,
);

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

final selectedCategoryProvider =
    NotifierProvider<SelectedCategoryNotifier, String>(
      SelectedCategoryNotifier.new,
    );

final completedOrdersProvider =
    NotifierProvider<CompletedOrdersNotifier, List<PosOrder>>(
      CompletedOrdersNotifier.new,
    );

final filteredProductsProvider = Provider<List<Product>>((ref) {
  final products = ref.watch(productsProvider);
  final category = ref.watch(selectedCategoryProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();

  return products.where((product) {
    final matchesCategory =
        category == kAllCategory || product.category == category;
    if (!matchesCategory) return false;
    if (query.isEmpty) return true;
    return product.name.toLowerCase().contains(query) ||
        product.sku.toLowerCase().contains(query) ||
        product.category.toLowerCase().contains(query);
  }).toList(growable: false);
});
