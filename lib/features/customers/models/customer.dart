import 'package:flutter/material.dart';

/// Plain data model for a customer record.
@immutable
class Customer {
  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.tier,
    required this.points,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final String tier;
  final int points;

  /// Initials shown in the customer avatar badge.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length > 1 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Color get tierColor => customerTierColor(tier);
}

/// Color associated with a customer loyalty tier.
Color customerTierColor(String tier) {
  return switch (tier) {
    'Gold' => const Color(0xFFD97706),
    'Silver' => const Color(0xFF64748B),
    _ => const Color(0xFF4257E8),
  };
}
