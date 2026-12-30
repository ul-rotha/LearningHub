import '../../../core/config/api_exception.dart';
import '../data/sample_customers.dart';
import '../models/customer.dart';
import '../models/customer_mod.dart';

/// Simple static fake API that behaves like a real REST backend.
///
/// Replace these methods with `http` calls using `ApiConfig.baseUrl` when your
/// real backend endpoints are ready.
class CustomerFakeApi {
  CustomerFakeApi._();

  static const Duration latency = Duration(milliseconds: 400);
  static final List<Customer> _items = List<Customer>.from(kSampleCustomers);
  static int _nextId = 100;

  /// Simulates `GET /api/customers`.
  static Future<List<Customer>> getCustomers() async {
    await Future<void>.delayed(latency);
    return List<Customer>.unmodifiable(_items);
  }

  /// Simulates `POST /api/customers`.
  static Future<Customer> createCustomer(CustomerMod mod) async {
    await Future<void>.delayed(latency);

    final phone = mod.phone.trim();
    final duplicate = _items.any((c) => c.phone == phone);
    if (duplicate) {
      throw ApiException('Phone "$phone" already exists.', statusCode: 409);
    }

    _nextId += 1;
    final created = mod.toCustomer('c$_nextId');
    _items.insert(0, created);
    return created;
  }

  /// Simulates `PUT /api/customers/{id}`.
  static Future<Customer> updateCustomer(String id, CustomerMod mod) async {
    await Future<void>.delayed(latency);

    final index = _items.indexWhere((c) => c.id == id);
    if (index == -1) {
      throw const ApiException('Customer not found.', statusCode: 404);
    }

    final phone = mod.phone.trim();
    final duplicate = _items.any((c) => c.id != id && c.phone == phone);
    if (duplicate) {
      throw ApiException('Phone "$phone" already exists.', statusCode: 409);
    }

    final updated = mod.toCustomer(id);
    _items[index] = updated;
    return updated;
  }

  /// Simulates `DELETE /api/customers/{id}`.
  static Future<void> deleteCustomer(String id) async {
    await Future<void>.delayed(latency);

    final index = _items.indexWhere((c) => c.id == id);
    if (index == -1) {
      throw const ApiException('Customer not found.', statusCode: 404);
    }

    _items.removeAt(index);
  }
}
