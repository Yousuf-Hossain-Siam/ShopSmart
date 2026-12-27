import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../../app/bottom_navigation.dart';
import '../../../../app/theme.dart';
import '../../../../core/network/network.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../../cart/presentation/widgets/cart_badge.dart';
import '../providers/product_list_notifier.dart';
import '../providers/product_providers.dart';
import '../../domain/entities/product.dart';
import '../widgets/product_card.dart';
import '../widgets/product_shimmer.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) => Consumer(
    builder: (context, ref, child) {
      final products = ref.watch(productListProvider);
      final categories = ref.watch(categoryProvider);
      final featuredProduct = ref.watch(featuredProductProvider);
      final connectivity = ref.watch(connectivityProvider);
      final offline =
          connectivity.value?.every(
            (result) => result == ConnectivityResult.none,
          ) ??
          false;

      return Scaffold(
        extendBody: true,
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ShopSmart',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                'Find something you love',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Settings',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.push('/settings'),
            ),
            // Sort button
            PopupMenuButton<ProductSortOption>(
              tooltip: 'Sort products',
              icon: const Icon(Icons.sort),
              initialValue: products.value?.sortOption,
              onSelected: (option) {
                ref.read(productListProvider.notifier).changeSort(option);
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: ProductSortOption.priceLowToHigh,
                  child: Row(
                    children: [
                      Icon(Icons.arrow_upward, size: 18),
                      SizedBox(width: 8),
                      Text('Price: Low → High'),
                    ],
                  ),
                ),

                PopupMenuItem(
                  value: ProductSortOption.priceHighToLow,
                  child: Row(
                    children: [
                      Icon(Icons.arrow_downward, size: 18),
                      SizedBox(width: 8),
                      Text('Price: High → Low'),
                    ],
                  ),
                ),

                PopupMenuItem(
                  value: ProductSortOption.ratingHighToLow,
                  child: Row(
                    children: [
                      Icon(Icons.star, size: 18),
                      SizedBox(width: 8),
                      Text('Rating: High → Low'),
                    ],
                  ),
                ),
              ],
            ),

            IconButton(
              tooltip: 'Cart',
              icon: const CartBadge(),
              onPressed: () => context.push('/cart'),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Column(
          children: [
            if (offline)
              MaterialBanner(
                content: const Text(
                  'You appear to be offline. Check your connection.',
                ),
                actions: [
                  TextButton(
                    onPressed: () =>
                        ref.read(productListProvider.notifier).refresh(),
                    child: const Text('RETRY'),
                  ),
                ],
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            const _ProductSearchField(),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Shop by category',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            SizedBox(
              height: 44,
              child: categories.when(
                loading: () => const Center(child: LinearProgressIndicator()),
                error: (_, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Categories unavailable'),
                      TextButton(
                        onPressed: () => ref.invalidate(categoryProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
                data: (items) {
                  final selected = products.value?.category;
                  return ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: const Text('All'),
                          showCheckmark: false,
                          selectedColor: AppTheme.lime,
                          side: BorderSide.none,
                          shape: const StadiumBorder(),
                          selected:
                              selected == null ||
                              products.value?.filter != ProductFilter.category,
                          onSelected: (_) {
                            _resetSearch(ref);
                            ref.read(productListProvider.notifier).resetToAll();
                          },
                        ),
                      ),
                      ...items.map((category) {
                        final selectedCategory =
                            selected == category.slug &&
                            products.value?.filter == ProductFilter.category;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(category.name),
                            showCheckmark: false,
                            selectedColor: AppTheme.lime,
                            side: BorderSide.none,
                            shape: const StadiumBorder(),
                            selected: selectedCategory,
                            onSelected: (_) {
                              _resetSearch(ref);
                              ref
                                  .read(productListProvider.notifier)
                                  .selectCategory(category.slug);
                            },
                          ),
                        );
                      }),
                    ],
                  );
                },
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () =>
                    ref.read(productListProvider.notifier).refresh(),
                child: products.when(
                  loading: () => const ProductShimmerGrid(),
                  error: (error, _) => ListView(
                    children: [
                      const SizedBox(height: 120),
                      const Icon(Icons.cloud_off_outlined, size: 64),
                      const SizedBox(height: 12),
                      const Text(
                        'We could not load products.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 5),
                      Center(
                        child: FilledButton(
                          onPressed: () =>
                              ref.read(productListProvider.notifier).refresh(),
                          child: const Text('Retry'),
                        ),
                      ),
                    ],
                  ),
                  data: (state) {
                    if (state.products.isEmpty) {
                      return ListView(
                        children: const [
                          SizedBox(height: 140),
                          Icon(Icons.inventory_2_outlined, size: 64),
                          SizedBox(height: 12),
                          Text(
                            'No products found.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      );
                    }
                    if (MediaQuery.sizeOf(context).width <= 0) {
                      return const SizedBox.shrink();
                    }
                    return NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        final metrics = notification.metrics;
                        if (metrics.axis == Axis.vertical &&
                            metrics.pixels > metrics.maxScrollExtent - 500) {
                          ref.read(productListProvider.notifier).loadMore();
                        }
                        return false;
                      },
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverToBoxAdapter(
                            child: featuredProduct.when(
                              data: (product) =>
                                  _FeaturedProductBanner(product: product),
                              loading: () => const SizedBox(
                                height: 168,
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                              error: (_, _) => const SizedBox.shrink(),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Products',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  Text(
                                    '${state.products.length} loaded',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(12, 12, 12, 112),
                            sliver: SliverGrid(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) =>
                                    ProductCard(product: state.products[index]),
                                childCount: state.products.length,
                              ),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 10,
                                    crossAxisSpacing: 10,
                                    childAspectRatio: 0.72,
                                  ),
                            ),
                          ),
                          if (state.isLoadingMore)
                            const SliverToBoxAdapter(
                              child: Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                            ),
                          if (state.paginationError != null)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  children: [
                                    Text(
                                      state.paginationError!,
                                      textAlign: TextAlign.center,
                                    ),
                                    TextButton(
                                      onPressed: () => ref
                                          .read(productListProvider.notifier)
                                          .loadMore(),
                                      child: const Text('Retry'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: AppBottomNavigation(
          location: GoRouterState.of(context).matchedLocation,
        ),
      );
    },
  );
}

class _ProductSearchField extends StatelessWidget {
  const _ProductSearchField();

  @override
  Widget build(BuildContext context) => Consumer(
    builder: (context, ref, child) {
      final searchQuery = ref.watch(searchQueryProvider);
      final resetVersion = ref.watch(searchFieldResetProvider);

      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: TextField(
          key: ValueKey(resetVersion),
          decoration: InputDecoration(
            hintText: 'Search products',
            prefixIcon: const Icon(Icons.search),
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            suffixIcon: searchQuery.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _resetSearch(ref);
                      ref.read(productListProvider.notifier).resetToAll();
                    },
                  ),
          ),
          onChanged: (value) {
            ref.read(searchQueryProvider.notifier).setQuery(value);
            ref.read(productListProvider.notifier).search(value);
          },
        ),
      );
    },
  );
}

void _resetSearch(WidgetRef ref) {
  ref.read(searchQueryProvider.notifier).clear();
  ref.read(searchFieldResetProvider.notifier).reset();
}

class _FeaturedProductBanner extends StatelessWidget {
  const _FeaturedProductBanner({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      child: InkWell(
        onTap: () => context.push('/product/${product.id}', extra: product),
        child: SizedBox(
          height: 168,
          child: Stack(
            children: [
              if (product.thumbnail.isNotEmpty)
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  width: MediaQuery.sizeOf(context).width * 0.48,
                  child: ColoredBox(
                    color: Colors.white,
                    child: CachedNetworkImage(
                      imageUrl: product.thumbnail,
                      fit: BoxFit.contain,
                      alignment: Alignment.center,
                      errorWidget: (_, _, _) =>
                          const Icon(Icons.broken_image_outlined, size: 48),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
                child: SizedBox(
                  width: MediaQuery.sizeOf(context).width * 0.48,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (product.discountPercentage > 0)
                        Container(
                          margin: const EdgeInsets.only(bottom: 5),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '-${product.discountPercentage.toStringAsFixed(0)}%',
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onErrorContainer,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      Text(
                        product.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: const Color(0xFF171914),
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              PriceFormatter.format(product.discountedPrice),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(
                                    color: const Color(0xFF171914),
                                    fontWeight: FontWeight.w900,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.star_rounded,
                            size: 17,
                            color: Colors.amber,
                          ),
                          Text(
                            product.rating.toStringAsFixed(1),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: const Color(0xFF171914),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                      if (product.discountPercentage > 0) ...[
                        const SizedBox(height: 3),
                        Text(
                          PriceFormatter.format(product.price),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                decoration: TextDecoration.lineThrough,
                                color: const Color(0xFF70756A),
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
