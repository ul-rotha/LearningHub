// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'table_management_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether table management and the POS table layout are enabled.
/// Persisted in [AppPreferences].

@ProviderFor(TableManagementEnabled)
final tableManagementEnabledProvider = TableManagementEnabledProvider._();

/// Whether table management and the POS table layout are enabled.
/// Persisted in [AppPreferences].
final class TableManagementEnabledProvider
    extends $NotifierProvider<TableManagementEnabled, bool> {
  /// Whether table management and the POS table layout are enabled.
  /// Persisted in [AppPreferences].
  TableManagementEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tableManagementEnabledProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tableManagementEnabledHash();

  @$internal
  @override
  TableManagementEnabled create() => TableManagementEnabled();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$tableManagementEnabledHash() =>
    r'5c930d339f556154881788f1e6923183a3111356';

/// Whether table management and the POS table layout are enabled.
/// Persisted in [AppPreferences].

abstract class _$TableManagementEnabled extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
