import 'package:flutter/material.dart';

import '../models/customer.dart';

/// Immutable form payload used when creating or updating a [Customer].
@immutable
class CustomerMod {
  const CustomerMod({
    required this.name,
    required this.phone,
    required this.email,
    required this.tier,
    required this.points,
  });

  final String name;
  final String phone;
  final String email;
  final String tier;
  final int points;

  factory CustomerMod.fromCustomer(Customer customer) {
    return CustomerMod(
      name: customer.name,
      phone: customer.phone,
      email: customer.email,
      tier: customer.tier,
      points: customer.points,
    );
  }

  Customer toCustomer(String id) {
    return Customer(
      id: id,
      name: name.trim(),
      phone: phone.trim(),
      email: email.trim(),
      tier: tier,
      points: points,
    );
  }
}
