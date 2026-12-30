import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/app_breakpoints.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/pos_theme.dart';
import '../../../core/utils/debouncer.dart';
import '../../../core/widgets/error_view.dart';
import '../data/sample_customers.dart';
import '../logic/customer_providers.dart';
import '../models/customer.dart';
import 'widgets/customer_delete_dialog.dart';
import 'widgets/customer_form_dialog.dart';
import 'widgets/customer_list_skeleton.dart';

/// Pure UI screen for managing customers (Create, Read, Update, Delete).
///
/// All state and mutations live in `lib/features/customers/logic/`.
class CustomersPage extends ConsumerStatefulWidget {
  const CustomersPage({super.key});

  @override
  ConsumerState<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends ConsumerState<CustomersPage> {
  final _searchController = TextEditingController();
  final _searchDebouncer = Debouncer();
  String? _deletingCustomerId;

  @override
  void dispose() {
    _searchDebouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCreateDialog() async {
    await showCustomerFormDialog(context);
  }

  Future<void> _openEditDialog(Customer customer) async {
    await showCustomerFormDialog(context, existing: customer);
  }

  Future<void> _confirmDelete(Customer customer) async {
    final confirmed = await showCustomerDeleteDialog(context, customer: customer);
    if (!confirmed || !mounted) return;

    setState(() => _deletingCustomerId = customer.id);
    final error = await ref
        .read(customerListProvider.notifier)
        .deleteCustomer(customer.id);
    if (!mounted) return;

    setState(() => _deletingCustomerId = null);
    if (error != null) return;
  }

  @override
  Widget build(BuildContext context) {
    final customersAsync = ref.watch(filteredCustomerListProvider);
    final selectedTier = ref.watch(customerTierFilterProvider);
    final isWide =
        MediaQuery.sizeOf(context).width >= AppBreakpoints.posSplitView;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header toolbar (search + Add Customer button)
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {});
                    _searchDebouncer.run(() {
                      ref
                          .read(customerSearchQueryProvider.notifier)
                          .update(value);
                    });
                  },
                  decoration: InputDecoration(
                    hintText: context.tr.searchCustomersHint,
                    hintStyle: const TextStyle(
                      color: PosTheme.muted,
                      fontSize: 14,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: PosTheme.muted,
                      size: 20,
                    ),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: context.tr.clearSearch,
                            onPressed: () {
                              _searchDebouncer.cancel();
                              _searchController.clear();
                              ref
                                  .read(customerSearchQueryProvider.notifier)
                                  .clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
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
                tooltip: 'Refresh customers',
                onPressed: customersAsync.isLoading
                    ? null
                    : () => ref.read(customerListProvider.notifier).refresh(),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: PosTheme.line),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: customersAsync.isLoading
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      )
                    : const Icon(Icons.refresh_rounded, color: PosTheme.ink),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: _openCreateDialog,
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.person_add_rounded, size: 19),
                label: Text(
                  isWide ? context.tr.addCustomer : context.tr.addShort,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Tier filter chips
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: [kAllCustomerTier, ...kCustomerTiers].length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final tier = [kAllCustomerTier, ...kCustomerTiers][index];
                final isSelected = tier == selectedTier;
                return ChoiceChip(
                  label: Text(
                    tier == kAllCustomerTier
                        ? context.tr.allCategory
                        : tier,
                  ),
                  selected: isSelected,
                  showCheckmark: false,
                  onSelected: (_) => ref
                      .read(customerTierFilterProvider.notifier)
                      .select(tier),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : PosTheme.ink,
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                  selectedColor: Theme.of(context).colorScheme.primary,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : PosTheme.line,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          // Customer list / table with real-world async states
          Expanded(
            child: customersAsync.when(
              skipLoadingOnRefresh: false,
              skipLoadingOnReload: false,
              loading: () => CustomerListSkeleton(isWide: isWide),
              error: (error, _) => ErrorView(
                title: context.tr.failedToLoadCustomers,
                message: error.toString(),
                retryLabel: context.tr.retry,
                onRetry: () => ref.read(customerListProvider.notifier).refresh(),
              ),
              data: (customers) => customers.isEmpty
                  ? const _EmptyCustomersView()
                  : isWide
                  ? _CustomersTableView(
                      customers: customers,
                      deletingCustomerId: _deletingCustomerId,
                      onEdit: _openEditDialog,
                      onDelete: _confirmDelete,
                    )
                  : _CustomersCardListView(
                      customers: customers,
                      deletingCustomerId: _deletingCustomerId,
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

class _CustomersTableView extends StatelessWidget {
  const _CustomersTableView({
    required this.customers,
    required this.deletingCustomerId,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Customer> customers;
  final String? deletingCustomerId;
  final ValueChanged<Customer> onEdit;
  final ValueChanged<Customer> onDelete;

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
                DataColumn(label: Text(context.tr.customerName)),
                DataColumn(label: Text(context.tr.phone)),
                DataColumn(label: Text(context.tr.email)),
                DataColumn(label: Text(context.tr.tier)),
                DataColumn(
                  label: Text(context.tr.loyaltyPoints),
                  numeric: true,
                ),
                DataColumn(label: Text(context.tr.actions)),
              ],
              rows: [
                for (final customer in customers)
                  DataRow(
                    cells: [
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _CustomerAvatar(customer: customer),
                            const SizedBox(width: 10),
                            Text(
                              customer.name,
                              style: const TextStyle(
                                color: PosTheme.ink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      DataCell(
                        Text(
                          customer.phone,
                          style: const TextStyle(color: PosTheme.muted),
                        ),
                      ),
                      DataCell(
                        Text(
                          customer.email.isEmpty ? '—' : customer.email,
                          style: const TextStyle(color: PosTheme.muted),
                        ),
                      ),
                      DataCell(_TierPill(customer: customer)),
                      DataCell(
                        Text(
                          '${customer.points}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit ${customer.name}',
                              onPressed: deletingCustomerId == customer.id
                                  ? null
                                  : () => onEdit(customer),
                              icon: Icon(
                                Icons.edit_outlined,
                                size: 19,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Delete ${customer.name}',
                              onPressed: deletingCustomerId == customer.id
                                  ? null
                                  : () => onDelete(customer),
                              icon: deletingCustomerId == customer.id
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Color(0xFFDC2626),
                                      ),
                                    )
                                  : const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 19,
                                      color: Color(0xFFDC2626),
                                    ),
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

class _CustomersCardListView extends StatelessWidget {
  const _CustomersCardListView({
    required this.customers,
    required this.deletingCustomerId,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Customer> customers;
  final String? deletingCustomerId;
  final ValueChanged<Customer> onEdit;
  final ValueChanged<Customer> onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: customers.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final customer = customers[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: PosTheme.line),
          ),
          child: Row(
            children: [
              _CustomerAvatar(customer: customer, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: PosTheme.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${customer.phone}${customer.email.isEmpty ? '' : ' • ${customer.email}'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: PosTheme.muted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _TierPill(customer: customer),
                        const SizedBox(width: 10),
                        Text(
                          '${customer.points} pts',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit ${customer.name}',
                onPressed: deletingCustomerId == customer.id
                    ? null
                    : () => onEdit(customer),
                icon: Icon(
                  Icons.edit_outlined,
                  size: 19,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              IconButton(
                tooltip: 'Delete ${customer.name}',
                onPressed: deletingCustomerId == customer.id
                    ? null
                    : () => onDelete(customer),
                icon: deletingCustomerId == customer.id
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFDC2626),
                        ),
                      )
                    : const Icon(
                        Icons.delete_outline_rounded,
                        size: 19,
                        color: Color(0xFFDC2626),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CustomerAvatar extends StatelessWidget {
  const _CustomerAvatar({required this.customer, this.size = 34});

  final Customer customer;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = customer.tierColor;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        customer.initials,
        style: TextStyle(
          color: color,
          fontSize: size * 0.38,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _TierPill extends StatelessWidget {
  const _TierPill({required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final color = customer.tierColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        customer.tier,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _EmptyCustomersView extends StatelessWidget {
  const _EmptyCustomersView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.people_outline_rounded,
            size: 42,
            color: PosTheme.muted,
          ),
          const SizedBox(height: 12),
          Text(
            context.tr.noCustomersFound,
            style: const TextStyle(
              color: PosTheme.ink,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr.tryAnotherCustomerKeyword,
            style: const TextStyle(color: PosTheme.muted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
