import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/pos_theme.dart';
import '../../../../core/widgets/gentle_dialog.dart';
import '../../../pos/data/sample_products.dart';
import '../../../pos/models/product.dart';
import '../../logic/product_providers.dart';
import '../../models/product_mod.dart';

/// Opens a modal form dialog to create a new product or edit an [existing] one.
/// Returns `true` when a change was saved successfully.
Future<bool?> showProductFormDialog(
  BuildContext context, {
  Product? existing,
}) {
  return showGentleDialog<bool>(
    context: context,
    builder: (_) => _ProductFormDialog(existing: existing),
  );
}

class _ProductFormDialog extends ConsumerStatefulWidget {
  const _ProductFormDialog({this.existing});

  final Product? existing;

  @override
  ConsumerState<_ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends ConsumerState<_ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _skuController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;

  late String _category;
  late Color _accentColor;
  late IconData _icon;
  String? _submitError;
  bool _isSaving = false;

  bool get _isEditing => widget.existing != null;

  static List<String> get _editableCategories =>
      kProductCategories.where((c) => c != kAllCategory).toList();

  @override
  void initState() {
    super.initState();
    final product = widget.existing;
    _nameController = TextEditingController(text: product?.name ?? '');
    _skuController = TextEditingController(text: product?.sku ?? '');
    _priceController = TextEditingController(
      text: product != null ? product.price.toStringAsFixed(2) : '',
    );
    _stockController = TextEditingController(
      text: product != null ? '${product.stock}' : '10',
    );
    _category = product?.category ?? _editableCategories.first;
    _accentColor = product?.accentColor ?? kProductColorPresets.first;
    _icon = product?.icon ?? kProductIconPresets.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSaving = true;
      _submitError = null;
    });

    final mod = ProductMod(
      sku: _skuController.text,
      name: _nameController.text,
      category: _category,
      price: double.parse(_priceController.text.trim()),
      stock: int.parse(_stockController.text.trim()),
      accentColor: _accentColor,
      icon: _icon,
    );

    final notifier = ref.read(productListProvider.notifier);
    final error = _isEditing
        ? await notifier.updateProduct(widget.existing!.id, mod)
        : await notifier.createProduct(mod);

    if (!mounted) return;

    if (error != null) {
      setState(() {
        _isSaving = false;
        _submitError = error;
      });
      return;
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(
        _isEditing ? context.tr.editProduct : context.tr.addProduct,
        style: const TextStyle(
          color: PosTheme.ink,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_submitError != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _submitError!,
                      style: const TextStyle(
                        color: Color(0xFFB91C1C),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: context.tr.productName,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a product name.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _skuController,
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: context.tr.sku,
                          hintText: 'COF-010',
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter a SKU.';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _category,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: context.tr.category,
                          border: const OutlineInputBorder(),
                        ),
                        items: [
                          for (final category in _editableCategories)
                            DropdownMenuItem(
                              value: category,
                              child: Text(
                                category,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _category = value);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: context.tr.price,
                          prefixText: '\$ ',
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          final parsed = double.tryParse(value?.trim() ?? '');
                          if (parsed == null || parsed <= 0) {
                            return 'Enter a valid price.';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _stockController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: context.tr.stockQty,
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          final parsed = int.tryParse(value?.trim() ?? '');
                          if (parsed == null || parsed < 0) {
                            return 'Enter 0 or more.';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  context.tr.colorLabel,
                  style: const TextStyle(
                    color: PosTheme.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final color in kProductColorPresets)
                      GestureDetector(
                        onTap: () => setState(() => _accentColor = color),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _accentColor == color
                                  ? PosTheme.ink
                                  : Colors.transparent,
                              width: 2.2,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  context.tr.iconLabel,
                  style: const TextStyle(
                    color: PosTheme.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final icon in kProductIconPresets)
                      InkWell(
                        onTap: () => setState(() => _icon = icon),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: _icon == icon
                                ? _accentColor.withValues(alpha: 0.14)
                                : PosTheme.canvas,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _icon == icon
                                  ? _accentColor
                                  : PosTheme.line,
                            ),
                          ),
                          child: Icon(
                            icon,
                            size: 18,
                            color: _icon == icon
                                ? _accentColor
                                : PosTheme.muted,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context, false),
          child: Text(context.tr.cancel),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _handleSave,
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  _isEditing
                      ? context.tr.saveChanges
                      : context.tr.createProduct,
                ),
        ),
      ],
    );
  }
}
