import 'package:flutter/material.dart';

/// Immutable product entity displayed in the Point of Sale catalog.
@immutable
class Product {
  const Product({
    required this.id,
    required this.sku,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    required this.accentColor,
    required this.icon,
    this.imageUrl,
  });

  final String id;
  final String sku;
  final String name;
  final String category;
  final double price;
  final int stock;
  final Color accentColor;
  final IconData icon;
  final String? imageUrl;

  bool get isOutOfStock => stock <= 0;
  bool get isLowStock => stock > 0 && stock <= 5;

  Product copyWith({
    String? id,
    String? sku,
    String? name,
    String? category,
    double? price,
    int? stock,
    Color? accentColor,
    IconData? icon,
    String? imageUrl,
  }) {
    return Product(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      accentColor: accentColor ?? this.accentColor,
      icon: icon ?? this.icon,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
