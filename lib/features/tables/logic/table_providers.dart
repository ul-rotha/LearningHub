import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/api_exception.dart';
import '../models/table_info.dart';
import '../models/table_mod.dart';
import 'table_fake_api.dart';

part 'table_providers.g.dart';

/// Async table list backed by [TableFakeApi].
/// Supports real-world loading, error, refresh, and CRUD states.
@riverpod
class TableList extends _$TableList {
  @override
  Future<List<TableInfo>> build() async {
    return TableFakeApi.getTables();
  }

  /// Re-fetches all tables from the fake API.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(TableFakeApi.getTables);
  }

  /// Sends `POST /api/tables` and refreshes state on success.
  /// Returns an error message on failure, or `null` when saved.
  Future<String?> createTable(TableMod mod) async {
    try {
      final created = await TableFakeApi.createTable(mod);
      final current = state.value ?? const <TableInfo>[];
      state = AsyncData([created, ...current]);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to create table. Please try again.';
    }
  }

  /// Sends `PUT /api/tables/{id}` and updates state on success.
  /// Returns an error message on failure, or `null` when saved.
  Future<String?> updateTable(String id, TableMod mod) async {
    try {
      final updated = await TableFakeApi.updateTable(id, mod);
      final current = state.value ?? const <TableInfo>[];
      state = AsyncData([
        for (final item in current) item.id == id ? updated : item,
      ]);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to update table. Please try again.';
    }
  }

  /// Sends `DELETE /api/tables/{id}` and removes it from state on success.
  /// Returns an error message on failure, or `null` when deleted.
  Future<String?> deleteTable(String id) async {
    try {
      await TableFakeApi.deleteTable(id);
      final current = state.value ?? const <TableInfo>[];
      state = AsyncData(
        current.where((t) => t.id != id).toList(growable: false),
      );
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to delete table. Please try again.';
    }
  }
}

/// Search text for the Tables page.
@riverpod
class TableSearchQuery extends _$TableSearchQuery {
  @override
  String build() => '';

  void update(String query) => state = query;

  void clear() => state = '';
}

/// Returns tables filtered by the current search text,
/// preserving loading and error states from [tableListProvider].
@riverpod
AsyncValue<List<TableInfo>> filteredTableList(Ref ref) {
  final tablesAsync = ref.watch(tableListProvider);
  final query = ref.watch(tableSearchQueryProvider).trim().toLowerCase();

  return tablesAsync.whenData((tables) {
    return tables
        .where((table) {
          if (query.isEmpty) return true;
          return table.name.toLowerCase().contains(query);
        })
        .toList(growable: false);
  });
}