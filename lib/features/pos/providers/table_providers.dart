import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/table.dart';

class TablesNotifier extends Notifier<List<TableInfo>> {
  @override
  List<TableInfo> build() => [
        for (int i = 1; i <= 12; i++)
          TableInfo(id: 't$i', label: 'Table $i', seats: i % 3 == 0 ? 6 : 4),
      ];
}

class SelectedTableNotifier extends Notifier<TableInfo?> {
  @override
  TableInfo? build() => null;

  void select(TableInfo? table) => state = table;
}

final tablesProvider = NotifierProvider<TablesNotifier, List<TableInfo>>(TablesNotifier.new);
final selectedTableProvider = NotifierProvider<SelectedTableNotifier, TableInfo?>(SelectedTableNotifier.new);
