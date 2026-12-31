import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../storage/app_preferences.dart';

part 'table_management_provider.g.dart';

/// Whether table management and the POS table layout are enabled.
/// Persisted in [AppPreferences].
@riverpod
class TableManagementEnabled extends _$TableManagementEnabled {
  @override
  bool build() => AppPreferences.tableManagementEnabled;

  void setEnabled(bool enabled) {
    state = enabled;
    AppPreferences.setTableManagementEnabled(enabled);
  }
}