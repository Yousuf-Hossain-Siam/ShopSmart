import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/price_formatter.dart';
import '../../../cart/presentation/providers/cart_notifier.dart';
import '../providers/checkout_provider.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) => Consumer(
    builder: (context, ref, child) {
      final cart = ref.watch(cartProvider);
      final checkout = ref.watch(checkoutProvider);
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: cart.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Could not load checkout'),
                TextButton(
                  onPressed: () => ref.invalidate(cartProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
          data: (state) {
            if (state.items.isEmpty) {
              return const Center(child: Text('Your cart is empty'));
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Order items',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                ...state.items.map(
                  (item) => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                        ),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: CachedNetworkImage(
                            imageUrl: item.thumbnail,
                            width: 64,
                            height: 64,
                            fit: BoxFit.contain,
                            errorWidget: (_, _, _) =>
                                const Icon(Icons.broken_image_outlined),
                          ),
                        ),
                        title: Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text('Quantity: ${item.quantity}'),
                        trailing: Text(
                          PriceFormatter.format(item.lineTotal),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Local checkout demo — no payment will be processed.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _SummaryRow(
                          label: 'Subtotal',
                          value: checkout.subtotal,
                        ),
                        _SummaryRow(
                          label: 'Delivery',
                          value: checkout.delivery,
                        ),
                        const Divider(),
                        _SummaryRow(
                          label: 'Grand Total',
                          value: checkout.grandTotal,
                          emphasized: true,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () async {
                    final total = checkout.grandTotal;
                    await ref.read(cartProvider.notifier).clear();
                    if (context.mounted) {
                      context.go('/order-success', extra: {'total': total});
                    }
                  },
                  child: const Text('Place Order'),
                ),
              ],
            );
          },
        ),
      );
    },
  );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });
  final String label;
  final double value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final style = emphasized
        ? Theme.of(context).textTheme.titleLarge
        : Theme.of(context).textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(PriceFormatter.format(value), style: style),
        ],
      ),
    );
  }
}
