import 'package:flutter/material.dart';

import '../../../core/localization/app_strings.dart';

const String kTableStatusActive = 'Active';
const String kTableStatusInactive = 'Inactive';

const List<String> kTableStatuses = [kTableStatusActive, kTableStatusInactive];

/// Plain data model for a restaurant table.
@immutable
class TableInfo {
  const TableInfo({
    required this.id,
    required this.name,
    required this.seats,
    required this.status,
  });

  final String id;
  final String name;
  final int seats;
  final String status;

  Color get statusColor => tableStatusColor(status);
}

/// Color associated with a table status.
Color tableStatusColor(String status) {
  return switch (status) {
    kTableStatusActive => const Color(0xFF15803D),
    _ => const Color(0xFF64748B),
  };
}

/// Localized label for a table status.
String tableStatusLabel(String status, AppStrings tr) {
  return switch (status) {
    kTableStatusActive => tr.activeStatus,
    kTableStatusInactive => tr.inactiveStatus,
    _ => status,
  };
}