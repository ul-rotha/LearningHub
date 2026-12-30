// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Async customer list backed by [CustomerFakeApi].
/// Supports real-world loading, error, refresh, and CRUD states.

@ProviderFor(CustomerList)
final customerListProvider = CustomerListProvider._();

/// Async customer list backed by [CustomerFakeApi].
/// Supports real-world loading, error, refresh, and CRUD states.
final class CustomerListProvider
    extends $AsyncNotifierProvider<CustomerList, List<Customer>> {
  /// Async customer list backed by [CustomerFakeApi].
  /// Supports real-world loading, error, refresh, and CRUD states.
  CustomerListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'customerListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$customerListHash();

  @$internal
  @override
  CustomerList create() => CustomerList();
}

String _$customerListHash() => r'027ddf98f1b3e3ae876e00a9761f3be8559fa39f';

/// Async customer list backed by [CustomerFakeApi].
/// Supports real-world loading, error, refresh, and CRUD states.

abstract class _$CustomerList extends $AsyncNotifier<List<Customer>> {
  FutureOr<List<Customer>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Customer>>, List<Customer>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Customer>>, List<Customer>>,
              AsyncValue<List<Customer>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Search text for the Customers page.

@ProviderFor(CustomerSearchQuery)
final customerSearchQueryProvider = CustomerSearchQueryProvider._();

/// Search text for the Customers page.
final class CustomerSearchQueryProvider
    extends $NotifierProvider<CustomerSearchQuery, String> {
  /// Search text for the Customers page.
  CustomerSearchQueryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'customerSearchQueryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$customerSearchQueryHash();

  @$internal
  @override
  CustomerSearchQuery create() => CustomerSearchQuery();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$customerSearchQueryHash() =>
    r'fc7ba9b910b942c4c447f5986872f6df6f90bee5';

/// Search text for the Customers page.

abstract class _$CustomerSearchQuery extends $Notifier<String> {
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

/// Selected tier chip for the Customers page.

@ProviderFor(CustomerTierFilter)
final customerTierFilterProvider = CustomerTierFilterProvider._();

/// Selected tier chip for the Customers page.
final class CustomerTierFilterProvider
    extends $NotifierProvider<CustomerTierFilter, String> {
  /// Selected tier chip for the Customers page.
  CustomerTierFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'customerTierFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$customerTierFilterHash();

  @$internal
  @override
  CustomerTierFilter create() => CustomerTierFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$customerTierFilterHash() =>
    r'aa496df56bcffc1c1f353da1201d9c5a29c3b2d1';

/// Selected tier chip for the Customers page.

abstract class _$CustomerTierFilter extends $Notifier<String> {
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

/// Returns customers filtered by the current search text and tier,
/// preserving loading and error states from [customerListProvider].

@ProviderFor(filteredCustomerList)
final filteredCustomerListProvider = FilteredCustomerListProvider._();

/// Returns customers filtered by the current search text and tier,
/// preserving loading and error states from [customerListProvider].

final class FilteredCustomerListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Customer>>,
          AsyncValue<List<Customer>>,
          AsyncValue<List<Customer>>
        >
    with $Provider<AsyncValue<List<Customer>>> {
  /// Returns customers filtered by the current search text and tier,
  /// preserving loading and error states from [customerListProvider].
  FilteredCustomerListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredCustomerListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredCustomerListHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<Customer>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<Customer>> create(Ref ref) {
    return filteredCustomerList(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<Customer>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<Customer>>>(value),
    );
  }
}

String _$filteredCustomerListHash() =>
    r'ebbeab5551b38c2d5cae3221f238cd0319c0699f';
