// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_columns_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Holds the active POS catalog grid column preference, persisted in
/// [AppPreferences].

@ProviderFor(CatalogColumns)
final catalogColumnsProvider = CatalogColumnsProvider._();

/// Holds the active POS catalog grid column preference, persisted in
/// [AppPreferences].
final class CatalogColumnsProvider
    extends $NotifierProvider<CatalogColumns, CatalogColumnsOption> {
  /// Holds the active POS catalog grid column preference, persisted in
  /// [AppPreferences].
  CatalogColumnsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogColumnsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogColumnsHash();

  @$internal
  @override
  CatalogColumns create() => CatalogColumns();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CatalogColumnsOption value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CatalogColumnsOption>(value),
    );
  }
}

String _$catalogColumnsHash() => r'fb688577362ee0b2329a9e2f85ca405fc995536d';

/// Holds the active POS catalog grid column preference, persisted in
/// [AppPreferences].

abstract class _$CatalogColumns extends $Notifier<CatalogColumnsOption> {
  CatalogColumnsOption build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CatalogColumnsOption, CatalogColumnsOption>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CatalogColumnsOption, CatalogColumnsOption>,
              CatalogColumnsOption,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
