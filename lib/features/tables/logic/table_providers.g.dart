// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'table_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Async table list backed by [TableFakeApi].
/// Supports real-world loading, error, refresh, and CRUD states.

@ProviderFor(TableList)
final tableListProvider = TableListProvider._();

/// Async table list backed by [TableFakeApi].
/// Supports real-world loading, error, refresh, and CRUD states.
final class TableListProvider
    extends $AsyncNotifierProvider<TableList, List<TableInfo>> {
  /// Async table list backed by [TableFakeApi].
  /// Supports real-world loading, error, refresh, and CRUD states.
  TableListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tableListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tableListHash();

  @$internal
  @override
  TableList create() => TableList();
}

String _$tableListHash() => r'58303b0405ab164dbf837fa3e8e700ea00c4e168';

/// Async table list backed by [TableFakeApi].
/// Supports real-world loading, error, refresh, and CRUD states.

abstract class _$TableList extends $AsyncNotifier<List<TableInfo>> {
  FutureOr<List<TableInfo>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<TableInfo>>, List<TableInfo>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<TableInfo>>, List<TableInfo>>,
              AsyncValue<List<TableInfo>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Search text for the Tables page.

@ProviderFor(TableSearchQuery)
final tableSearchQueryProvider = TableSearchQueryProvider._();

/// Search text for the Tables page.
final class TableSearchQueryProvider
    extends $NotifierProvider<TableSearchQuery, String> {
  /// Search text for the Tables page.
  TableSearchQueryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tableSearchQueryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tableSearchQueryHash();

  @$internal
  @override
  TableSearchQuery create() => TableSearchQuery();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$tableSearchQueryHash() => r'b5fb3cd6a9c4c9462d495ac17fc198b6e2d8ac4c';

/// Search text for the Tables page.

abstract class _$TableSearchQuery extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Returns tables filtered by the current search text,
/// preserving loading and error states from [tableListProvider].

@ProviderFor(filteredTableList)
final filteredTableListProvider = FilteredTableListProvider._();

/// Returns tables filtered by the current search text,
/// preserving loading and error states from [tableListProvider].

final class FilteredTableListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TableInfo>>,
          AsyncValue<List<TableInfo>>,
          AsyncValue<List<TableInfo>>
        >
    with $Provider<AsyncValue<List<TableInfo>>> {
  /// Returns tables filtered by the current search text,
  /// preserving loading and error states from [tableListProvider].
  FilteredTableListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredTableListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredTableListHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<TableInfo>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<TableInfo>> create(Ref ref) {
    return filteredTableList(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<TableInfo>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<TableInfo>>>(value),
    );
  }
}

String _$filteredTableListHash() => r'a19199504adf7f4e160d1b17abce42eaa1c9d10f';
