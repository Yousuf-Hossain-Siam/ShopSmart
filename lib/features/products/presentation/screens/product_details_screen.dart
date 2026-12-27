import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/price_formatter.dart';
import '../../../cart/presentation/providers/cart_notifier.dart';
import '../../../cart/presentation/widgets/cart_badge.dart';
import '../../domain/entities/product.dart';
import '../providers/product_providers.dart';
import '../widgets/low_stock_tag.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({
    super.key,
    required this.productId,
    this.product,
  });
  final int productId;
  final Object? product;

  @override
  Widget build(BuildContext context) => Consumer(
    builder: (context, ref, child) {
      final initial = product is Product ? product as Product : null;
      final details = ref.watch(productDetailsProvider(productId));
      return Scaffold(
        appBar: AppBar(
          title: const Text('Product details'),
          actions: [
            IconButton(
              tooltip: 'Cart',
              onPressed: () => context.push('/cart'),
              icon: const CartBadge(),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: details.when(
          loading: () => initial == null
              ? const Center(child: CircularProgressIndicator())
              : _ProductDetailsBody(product: initial),
          error: (_, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Could not load product details'),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () =>
                      ref.invalidate(productDetailsProvider(productId)),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
          data: (item) => _ProductDetailsBody(product: item),
        ),
      );
    },
  );
}

class _ProductDetailsBody extends StatelessWidget {
  const _ProductDetailsBody({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) => Consumer(
    builder: (context, ref, child) {
      final images = product.images.isEmpty
          ? [product.thumbnail]
          : product.images;
      final cart = ref.watch(cartProvider);
      final cartItem = cart.value?.items
          .where((item) => item.productId == product.id)
          .firstOrNull;
      final atStockLimit =
          cartItem != null && cartItem.quantity >= product.stock;
      return Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: ColoredBox(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                      child: SizedBox(
                        height: 320,
                        child: PageView.builder(
                          itemCount: images.length,
                          itemBuilder: (context, index) {
                            final image = CachedNetworkImage(
                              imageUrl: images[index],
                              fit: BoxFit.contain,
                              errorWidget: (_, _, _) => const Icon(
                                Icons.broken_image_outlined,
                                size: 64,
                              ),
                            );
                            return index == 0
                                ? Hero(
                                    tag: 'product-${product.id}',
                                    child: image,
                                  )
                                : image;
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.title,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      if (product.stock < 10) ...[
                        const SizedBox(height: 8),
                        const LowStockTag(),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          if (product.category.isNotEmpty)
                            Chip(label: Text(product.category)),
                          if (product.brand.isNotEmpty)
                            Chip(label: Text(product.brand)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Colors.amber),
                          Text(' ${product.rating.toStringAsFixed(1)}'),
                          const SizedBox(width: 16),
                          Text(
                            product.isAvailable
                                ? '${product.stock} in stock'
                                : product.availabilityStatus,
                            style: TextStyle(
                              color: product.isAvailable
                                  ? Colors.green
                                  : Theme.of(context).colorScheme.error,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text(
                            PriceFormatter.format(product.discountedPrice),
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(width: 12),
                          if (product.discountPercentage > 0)
                            Text(
                              PriceFormatter.format(product.price),
                              style: const TextStyle(
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          const SizedBox(width: 8),
                          if (product.discountPercentage > 0)
                            Chip(
                              label: Text(
                                '-${product.discountPercentage.toStringAsFixed(0)}%',
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Description',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      Text(product.description),
                      const SizedBox(height: 16),
                      if (product.shippingInformation.isNotEmpty)
                        Text('Shipping: ${product.shippingInformation}'),
                      if (product.warrantyInformation.isNotEmpty)
                        Text('Warranty: ${product.warrantyInformation}'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: !product.isAvailable || atStockLimit
                      ? null
                      : () async {
                          final added = await ref
                              .read(cartProvider.notifier)
                              .addProduct(product);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  added
                                      ? 'Added to cart'
                                      : 'Stock limit reached',
                                ),
                              ),
                            );
                          }
                        },
                  icon: const Icon(Icons.add_shopping_cart),
                  label: Text(
                    !product.isAvailable
                        ? 'Unavailable'
                        : atStockLimit
                        ? 'Stock limit reached'
                        : 'Add to bag · ${PriceFormatter.format(product.discountedPrice)}',
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
