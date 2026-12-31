import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/app_breakpoints.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/pos_theme.dart';
import '../../../core/utils/debouncer.dart';
import '../../../core/widgets/add_button.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/skeleton_box.dart';
import '../logic/table_providers.dart';
import '../models/table_info.dart';
import 'widgets/table_delete_dialog.dart';
import 'widgets/table_form_dialog.dart';

/// Pure UI screen for managing restaurant tables (Create, Read, Update, Delete).
///
/// All state and mutations live in `lib/features/tables/logic/`.
class TablesPage extends ConsumerStatefulWidget {
  const TablesPage({super.key});

  @override
  ConsumerState<TablesPage> createState() => _TablesPageState();
}

class _TablesPageState extends ConsumerState<TablesPage> {
  final _searchController = TextEditingController();
  final _searchDebouncer = Debouncer();
  String? _deletingTableId;

  @override
  void dispose() {
    _searchDebouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCreateDialog() async {
    await showTableFormDialog(context);
  }

  Future<void> _openEditDialog(TableInfo table) async {
    await showTableFormDialog(context, existing: table);
  }

  Future<void> _confirmDelete(TableInfo table) async {
    final confirmed = await showTableDeleteDialog(context, table: table);
    if (!confirmed || !mounted) return;

    setState(() => _deletingTableId = table.id);
    final error = await ref.read(tableListProvider.notifier).deleteTable(table.id);
    if (!mounted) return;

    setState(() => _deletingTableId = null);
    if (error != null) return;
  }

  @override
  Widget build(BuildContext context) {
    final tablesAsync = ref.watch(filteredTableListProvider);
    final isWide = MediaQuery.sizeOf(context).width >= AppBreakpoints.posSplitView;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header toolbar (search + Add Table button)
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {});
                    _searchDebouncer.run(() {
                      ref.read(tableSearchQueryProvider.notifier).update(value);
                    });
                  },
                  decoration: InputDecoration(
                    hintText: context.tr.searchTablesHint,
                    hintStyle: const TextStyle(color: PosTheme.muted, fontSize: 14),
                    prefixIcon: const Icon(Icons.search_rounded, color: PosTheme.muted, size: 20),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: context.tr.clearSearch,
                            onPressed: () {
                              _searchDebouncer.cancel();
                              _searchController.clear();
                              ref.read(tableSearchQueryProvider.notifier).clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: PosTheme.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: PosTheme.line),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Refresh tables',
                onPressed: tablesAsync.isLoading ? null : () => ref.read(tableListProvider.notifier).refresh(),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: PosTheme.line),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: tablesAsync.isLoading
                    ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).colorScheme.primary))
                    : const Icon(Icons.refresh_rounded, color: PosTheme.ink),
              ),
              const SizedBox(width: 8),
              AddButton(onPressed: _openCreateDialog, label: 'Add', icon: Icons.table_restaurant_rounded),
            ],
          ),
          const SizedBox(height: 14),
          // Table list / table with real-world async states
          Expanded(
            child: tablesAsync.when(
              skipLoadingOnRefresh: false,
              skipLoadingOnReload: false,
              loading: () => const LineListSkeleton(),
              error: (error, _) => ErrorView(
                title: context.tr.failedToLoadTables,
                message: error.toString(),
                retryLabel: context.tr.retry,
                onRetry: () => ref.read(tableListProvider.notifier).refresh(),
              ),
              data: (tables) => tables.isEmpty
                  ? const _EmptyTablesView()
                  : isWide
                  ? _TablesTableView(
                      tables: tables,
                      deletingTableId: _deletingTableId,
                      onEdit: _openEditDialog,
                      onDelete: _confirmDelete,
                    )
                  : _TablesCardListView(
                      tables: tables,
                      deletingTableId: _deletingTableId,
                      onEdit: _openEditDialog,
                      onDelete: _confirmDelete,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TablesTableView extends StatelessWidget {
  const _TablesTableView({
    required this.tables,
    required this.deletingTableId,
    required this.onEdit,
    required this.onDelete,
  });

  final List<TableInfo> tables;
  final String? deletingTableId;
  final ValueChanged<TableInfo> onEdit;
  final ValueChanged<TableInfo> onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PosTheme.line),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SingleChildScrollView(
          child: SizedBox(
            width: double.infinity,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(PosTheme.canvas),
              columnSpacing: 20,
              horizontalMargin: 18,
              columns: [
                DataColumn(label: Text(context.tr.tableName)),
                DataColumn(label: Text(context.tr.tableSeats), numeric: true),
                DataColumn(label: Text(context.tr.tableStatus)),
                DataColumn(label: Text(context.tr.actions)),
              ],
              rows: [
                for (final table in tables)
                  DataRow(
                    cells: [
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _TableAvatar(table: table),
                            const SizedBox(width: 10),
                            Text(
                              table.name,
                              style: const TextStyle(color: PosTheme.ink, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      DataCell(
                        Text('${table.seats}', style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      DataCell(_StatusPill(table: table)),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit ${table.name}',
                              onPressed: deletingTableId == table.id ? null : () => onEdit(table),
                              icon: Icon(Icons.edit_outlined, size: 19, color: Theme.of(context).colorScheme.primary),
                            ),
                            IconButton(
                              tooltip: 'Delete ${table.name}',
                              onPressed: deletingTableId == table.id ? null : () => onDelete(table),
                              icon: deletingTableId == table.id
                                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFDC2626)))
                                  : const Icon(Icons.delete_outline_rounded, size: 19, color: Color(0xFFDC2626)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TablesCardListView extends StatelessWidget {
  const _TablesCardListView({
    required this.tables,
    required this.deletingTableId,
    required this.onEdit,
    required this.onDelete,
  });

  final List<TableInfo> tables;
  final String? deletingTableId;
  final ValueChanged<TableInfo> onEdit;
  final ValueChanged<TableInfo> onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: tables.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final table = tables[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: PosTheme.line),
          ),
          child: Row(
            children: [
              _TableAvatar(table: table, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      table.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: PosTheme.ink, fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${table.seats} seats',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: PosTheme.muted, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    _StatusPill(table: table),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit ${table.name}',
                onPressed: deletingTableId == table.id ? null : () => onEdit(table),
                icon: Icon(Icons.edit_outlined, size: 19, color: Theme.of(context).colorScheme.primary),
              ),
              IconButton(
                tooltip: 'Delete ${table.name}',
                onPressed: deletingTableId == table.id ? null : () => onDelete(table),
                icon: deletingTableId == table.id
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFDC2626)))
                    : const Icon(Icons.delete_outline_rounded, size: 19, color: Color(0xFFDC2626)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TableAvatar extends StatelessWidget {
  const _TableAvatar({required this.table, this.size = 34});

  final TableInfo table;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = table.statusColor;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Icon(
        Icons.table_restaurant_rounded,
        size: size * 0.52,
        color: color,
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.table});

  final TableInfo table;

  @override
  Widget build(BuildContext context) {
    final color = table.statusColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
      child: Text(
        tableStatusLabel(table.status, context.tr),
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _EmptyTablesView extends StatelessWidget {
  const _EmptyTablesView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.table_restaurant_outlined, size: 42, color: PosTheme.muted),
          const SizedBox(height: 12),
          Text(
            context.tr.noTablesFound,
            style: const TextStyle(color: PosTheme.ink, fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(context.tr.tryAnotherTableKeyword, style: const TextStyle(color: PosTheme.muted, fontSize: 13)),
        ],
      ),
    );
  }
}