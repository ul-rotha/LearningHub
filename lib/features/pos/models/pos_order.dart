import 'package:flutter/material.dart';

import 'cart_item.dart';

/// Supported payment methods for Point of Sale checkout.
enum PaymentMethod {
  cash(label: 'Cash', icon: Icons.payments_outlined),
  card(label: 'Card', icon: Icons.credit_card_rounded),
  qr(label: 'QR Pay', icon: Icons.qr_code_2_rounded);

  const PaymentMethod({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

/// Completed POS order record stored in local session history.
@immutable
class PosOrder {
  const PosOrder({
    required this.orderNumber,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.discount,
    required this.total,
    required this.paymentMethod,
    required this.amountPaid,
    required this.change,
    required this.createdAt,
  });

  final String orderNumber;
  final List<CartItem> items;
  final double subtotal;
  final double tax;
  final double discount;
  final double total;
  final PaymentMethod paymentMethod;
  final double amountPaid;
  final double change;
  final DateTime createdAt;

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);
}
