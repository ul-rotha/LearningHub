import 'package:flutter/foundation.dart';

@immutable
class TableInfo {
  const TableInfo({
    required this.id,
    required this.label,
    this.seats = 4,
    this.occupied = false,
  });

  final String id;
  final String label;
  final int seats;
  final bool occupied;

  TableInfo copyWith({String? label, int? seats, bool? occupied}) => TableInfo(
        id: id,
        label: label ?? this.label,
        seats: seats ?? this.seats,
        occupied: occupied ?? this.occupied,
      );
}
