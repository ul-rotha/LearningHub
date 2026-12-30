import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/api_exception.dart';
import '../data/sample_customers.dart';
import '../models/customer.dart';
import '../models/customer_mod.dart';
import 'customer_fake_api.dart';

part 'customer_providers.g.dart';

/// Async customer list backed by [CustomerFakeApi].
/// Supports real-world loading, error, refresh, and CRUD states.
@riverpod
class CustomerList extends _$CustomerList {
  @override
  Future<List<Customer>> build() async {
    return CustomerFakeApi.getCustomers();
  }

  /// Re-fetches all customers from the fake API.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(CustomerFakeApi.getCustomers);
  }

  /// Sends `POST /api/customers` and refreshes state on success.
  /// Returns an error message on failure, or `null` when saved.
  Future<String?> createCustomer(CustomerMod mod) async {
    try {
      final created = await CustomerFakeApi.createCustomer(mod);
      final current = state.value ?? const <Customer>[];
      state = AsyncData([created, ...current]);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to create customer. Please try again.';
    }
  }

  /// Sends `PUT /api/customers/{id}` and updates state on success.
  /// Returns an error message on failure, or `null` when saved.
  Future<String?> updateCustomer(String id, CustomerMod mod) async {
    try {
      final updated = await CustomerFakeApi.updateCustomer(id, mod);
      final current = state.value ?? const <Customer>[];
      state = AsyncData([
        for (final item in current) item.id == id ? updated : item,
      ]);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to update customer. Please try again.';
    }
  }

  /// Sends `DELETE /api/customers/{id}` and removes it from state on success.
  /// Returns an error message on failure, or `null` when deleted.
  Future<String?> deleteCustomer(String id) async {
    try {
      await CustomerFakeApi.deleteCustomer(id);
      final current = state.value ?? const <Customer>[];
      state = AsyncData(
        current.where((c) => c.id != id).toList(growable: false),
      );
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to delete customer. Please try again.';
    }
  }
}

/// Search text for the Customers page.
@riverpod
class CustomerSearchQuery extends _$CustomerSearchQuery {
  @override
  String build() => '';

  void update(String query) => state = query;

  void clear() => state = '';
}

/// Selected tier chip for the Customers page.
@riverpod
class CustomerTierFilter extends _$CustomerTierFilter {
  @override
  String build() => kAllCustomerTier;

  void select(String tier) => state = tier;
}

/// Returns customers filtered by the current search text and tier,
/// preserving loading and error states from [customerListProvider].
@riverpod
AsyncValue<List<Customer>> filteredCustomerList(Ref ref) {
  final customersAsync = ref.watch(customerListProvider);
  final tier = ref.watch(customerTierFilterProvider);
  final query = ref.watch(customerSearchQueryProvider).trim().toLowerCase();

  return customersAsync.whenData((customers) {
    return customers
        .where((customer) {
          final matchesTier =
              tier == kAllCustomerTier || customer.tier == tier;
          if (!matchesTier) return false;
          if (query.isEmpty) return true;
          return customer.name.toLowerCase().contains(query) ||
              customer.phone.toLowerCase().contains(query) ||
              customer.email.toLowerCase().contains(query);
        })
        .toList(growable: false);
  });
}
