import 'package:flutter/material.dart';

import '../../pos/models/product.dart';

/// Immutable form payload used when creating or updating a [Product].
@immutable
class ProductMod {
  const ProductMod({
    required this.sku,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    required this.accentColor,
    required this.icon,
    this.imageUrl,
  });

  final String sku;
  final String name;
  final String category;
  final double price;
  final int stock;
  final Color accentColor;
  final IconData icon;
  final String? imageUrl;

  factory ProductMod.fromProduct(Product product) {
    return ProductMod(
      sku: product.sku,
      name: product.name,
      category: product.category,
      price: product.price,
      stock: product.stock,
      accentColor: product.accentColor,
      icon: product.icon,
      imageUrl: product.imageUrl,
    );
  }

  Product toProduct(String id) {
    return Product(
      id: id,
      sku: sku.trim().toUpperCase(),
      name: name.trim(),
      category: category,
      price: price,
      stock: stock,
      accentColor: accentColor,
      icon: icon,
      imageUrl: imageUrl,
    );
  }
}

/// Visual presets offered in the product form dialog.
const List<Color> kProductColorPresets = [
  Color(0xFF4257E8),
  Color(0xFF6D4C41),
  Color(0xFF43A047),
  Color(0xFFFB8C00),
  Color(0xFF5C6BC0),
  Color(0xFF0288D1),
  Color(0xFFD81B60),
];

const List<IconData> kProductIconPresets = [
  Icons.inventory_2_rounded,
  Icons.coffee_rounded,
  Icons.local_cafe_rounded,
  Icons.emoji_food_beverage_rounded,
  Icons.bakery_dining_rounded,
  Icons.lunch_dining_rounded,
  Icons.local_drink_rounded,
  Icons.cake_rounded,
];
