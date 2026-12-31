import 'package:flutter/material.dart';

import '../../../core/theme/pos_theme.dart';
import '../models/product.dart';

/// A single product grid item displayed in the POS catalog.
class ProductGridItem extends StatelessWidget {
  const ProductGridItem({super.key, required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: PosTheme.line),
          ),
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox.expand(child: _ProductGridImage(product: product)),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: PosTheme.ink, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  maxLines: 1,
                  style: TextStyle(color: primary, fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductGridImage extends StatelessWidget {
  const _ProductGridImage({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      color: product.accentColor.withValues(alpha: 0.1),
      child: Center(child: Icon(product.icon, size: 34, color: product.accentColor)),
    );

    final url = product.imageUrl?.trim();
    if (url == null || url.isEmpty) return fallback;

    return Image.network(url, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback);
  }
}
