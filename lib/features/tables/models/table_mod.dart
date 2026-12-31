import 'package:flutter/material.dart';

import '../models/table_info.dart';

/// Immutable form payload used when creating or updating a [TableInfo].
@immutable
class TableMod {
  const TableMod({
    required this.name,
    required this.seats,
    required this.status,
  });

  final String name;
  final int seats;
  final String status;

  factory TableMod.fromTable(TableInfo table) {
    return TableMod(
      name: table.name,
      seats: table.seats,
      status: table.status,
    );
  }

  TableInfo toTable(String id) {
    return TableInfo(
      id: id,
      name: name.trim(),
      seats: seats,
      status: status,
    );
  }
}