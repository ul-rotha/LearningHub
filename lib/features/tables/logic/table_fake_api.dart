import '../../../core/config/api_exception.dart';
import '../data/sample_tables.dart';
import '../models/table_info.dart';
import '../models/table_mod.dart';

/// Simple static fake API that behaves like a real REST backend.
///
/// Replace these methods with `http` calls using `ApiConfig.baseUrl` when your
/// real backend endpoints are ready.
class TableFakeApi {
  TableFakeApi._();

  static const Duration latency = Duration(milliseconds: 400);
  static final List<TableInfo> _items = List<TableInfo>.from(kSampleTables);
  static int _nextId = 100;

  /// Simulates `GET /api/tables`.
  static Future<List<TableInfo>> getTables() async {
    await Future<void>.delayed(latency);
    return List<TableInfo>.unmodifiable(_items);
  }

  /// Simulates `POST /api/tables`.
  static Future<TableInfo> createTable(TableMod mod) async {
    await Future<void>.delayed(latency);

    final name = mod.name.trim();
    final duplicate = _items.any((t) => t.name == name);
    if (duplicate) {
      throw ApiException('Table "$name" already exists.', statusCode: 409);
    }

    _nextId += 1;
    final created = mod.toTable('t$_nextId');
    _items.insert(0, created);
    return created;
  }

  /// Simulates `PUT /api/tables/{id}`.
  static Future<TableInfo> updateTable(String id, TableMod mod) async {
    await Future<void>.delayed(latency);

    final index = _items.indexWhere((t) => t.id == id);
    if (index == -1) {
      throw const ApiException('Table not found.', statusCode: 404);
    }

    final name = mod.name.trim();
    final duplicate = _items.any((t) => t.id != id && t.name == name);
    if (duplicate) {
      throw ApiException('Table "$name" already exists.', statusCode: 409);
    }

    final updated = mod.toTable(id);
    _items[index] = updated;
    return updated;
  }

  /// Simulates `DELETE /api/tables/{id}`.
  static Future<void> deleteTable(String id) async {
    await Future<void>.delayed(latency);

    final index = _items.indexWhere((t) => t.id == id);
    if (index == -1) {
      throw const ApiException('Table not found.', statusCode: 404);
    }

    _items.removeAt(index);
  }
}