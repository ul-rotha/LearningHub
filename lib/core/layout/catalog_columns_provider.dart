import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../storage/app_preferences.dart';
import 'app_breakpoints.dart';

part 'catalog_columns_provider.g.dart';

/// Column count options for the POS product catalog grid.
enum CatalogColumnsOption {
  auto(null),
  two(2),
  three(3),
  four(4),
  five(5),
  six(6);

  const CatalogColumnsOption(this.fixedColumns);

  final int? fixedColumns;

  int resolve(double availableWidth) {
    return fixedColumns ?? AppBreakpoints.catalogColumnsForWidth(availableWidth);
  }
}

/// Holds the active POS catalog grid column preference, persisted in
/// [AppPreferences].
@riverpod
class CatalogColumns extends _$CatalogColumns {
  @override
  CatalogColumnsOption build() => AppPreferences.catalogColumns;

  void select(CatalogColumnsOption option) {
    state = option;
    AppPreferences.setCatalogColumns(option);
  }
}
