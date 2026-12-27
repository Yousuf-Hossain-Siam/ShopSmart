import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/constants.dart';
import '../../domain/entities/product.dart';
import 'product_providers.dart';

enum ProductFilter { all, search, category }

enum ProductSortOption { priceLowToHigh, priceHighToLow, ratingHighToLow }

class ProductListState {
  const ProductListState({
    this.products = const [],
    this.skip = 0,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.paginationError,
    this.filter = ProductFilter.all,
    this.query = '',
    this.category,
    this.sortOption = ProductSortOption.priceLowToHigh,
  });

  final List<Product> products;
  final int skip;
  final bool hasMore;
  final bool isLoadingMore;
  final String? paginationError;
  final ProductFilter filter;
  final String query;
  final String? category;
  final ProductSortOption sortOption;

  ProductListState copyWith({
    List<Product>? products,
    int? skip,
    bool? hasMore,
    bool? isLoadingMore,
    Object? paginationError = _unset,
    ProductFilter? filter,
    String? query,
    Object? category = _unset,
    ProductSortOption? sortOption,
  }) => ProductListState(
    products: products ?? this.products,
    skip: skip ?? this.skip,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    paginationError: identical(paginationError, _unset)
        ? this.paginationError
        : paginationError as String?,
    filter: filter ?? this.filter,
    query: query ?? this.query,
    category: identical(category, _unset) ? this.category : category as String?,
    sortOption: sortOption ?? this.sortOption,
  );
}

const _unset = Object();

class ProductListNotifier extends AsyncNotifier<ProductListState> {
  Timer? _searchTimer;
  int _generation = 0;
  bool _requestInProgress = false;

  // Keeps sorting preference even while the provider is loading.
  ProductSortOption _sortOption = ProductSortOption.priceLowToHigh;

  @override
  Future<ProductListState> build() async {
    ref.onDispose(() {
      _searchTimer?.cancel();
      _generation++;
    });

    return _loadFirst(ProductFilter.all, '', null);
  }

  Future<void> refresh() async {
    final current = state.value;

    await _loadFirst(
      current?.filter ?? ProductFilter.all,
      current?.query ?? '',
      current?.category,
    );
  }

  Future<void> resetToAll() => _loadFirst(ProductFilter.all, '', null);

  Future<void> selectCategory(String? category) async {
    if (category == null) {
      await resetToAll();
      return;
    }

    await _loadFirst(ProductFilter.category, '', category);
  }

  void search(String query) {
    _searchTimer?.cancel();

    if (query.trim().isEmpty) {
      resetToAll();
      return;
    }

    _searchTimer = Timer(const Duration(milliseconds: 400), () {
      _loadFirst(ProductFilter.search, query.trim(), null);
    });
  }

  // Change sorting option.
  void changeSort(ProductSortOption option) {
    _sortOption = option;

    final current = state.value;

    if (current == null) return;

    final sortedProducts = [...current.products];

    _sortProducts(sortedProducts, option);

    state = AsyncData(
      current.copyWith(products: sortedProducts, sortOption: option),
    );
  }

  // Sort products locally.
  void _sortProducts(List<Product> products, ProductSortOption option) {
    switch (option) {
      case ProductSortOption.priceLowToHigh:
        products.sort((a, b) => a.price.compareTo(b.price));
        break;

      case ProductSortOption.priceHighToLow:
        products.sort((a, b) => b.price.compareTo(a.price));
        break;

      case ProductSortOption.ratingHighToLow:
        products.sort((a, b) => b.rating.compareTo(a.rating));
        break;
    }
  }

  // Load the next page.
  Future<void> loadMore() async {
    final current = state.value;

    if (current == null ||
        _requestInProgress ||
        current.isLoadingMore ||
        !current.hasMore ||
        current.products.length < AppConstants.pageSize) {
      return;
    }

    _requestInProgress = true;

    final generation = _generation;

    state = AsyncData(
      current.copyWith(isLoadingMore: true, paginationError: null),
    );

    try {
      final nextSkip = current.skip + AppConstants.pageSize;

      final page = await _fetch(
        current.filter,
        current.query,
        current.category,
        nextSkip,
      );

      if (generation != _generation) return;

      // Combine existing products and newly loaded products.
      final updatedProducts = [...current.products, ...page];

      // Apply the selected sorting to all products.
      _sortProducts(updatedProducts, current.sortOption);

      state = AsyncData(
        current.copyWith(
          products: updatedProducts,
          skip: nextSkip,
          hasMore: page.length >= AppConstants.pageSize,
          isLoadingMore: false,
          sortOption: current.sortOption,
        ),
      );
    } catch (_) {
      if (generation == _generation) {
        state = AsyncData(
          current.copyWith(
            isLoadingMore: false,
            paginationError: 'Could not load more products.',
          ),
        );
      }
    } finally {
      _requestInProgress = false;
    }
  }

  // Load first page.
  Future<ProductListState> _loadFirst(
    ProductFilter filter,
    String query,
    String? category,
  ) async {
    _generation++;
    _requestInProgress = false;

    final generation = _generation;

    state = const AsyncLoading();

    try {
      final page = await _fetch(filter, query, category, 0);

      if (generation != _generation) {
        return ProductListState(
          filter: filter,
          query: query,
          category: category,
          sortOption: _sortOption,
        );
      }

      // Apply currently selected sorting.
      _sortProducts(page, _sortOption);

      final result = ProductListState(
        products: page,
        skip: 0,
        hasMore: page.length >= AppConstants.pageSize,
        filter: filter,
        query: query,
        category: category,
        sortOption: _sortOption,
      );

      state = AsyncData(result);

      return result;
    } catch (error) {
      if (generation == _generation) {
        state = AsyncError(error, StackTrace.current);
      }

      return ProductListState(
        filter: filter,
        query: query,
        category: category,
        sortOption: _sortOption,
      );
    }
  }

  Future<List<Product>> _fetch(
    ProductFilter filter,
    String query,
    String? category,
    int skip,
  ) {
    if (filter == ProductFilter.search) {
      return ref
          .read(searchProductsProvider)
          .call(query, AppConstants.pageSize, skip);
    }

    if (filter == ProductFilter.category && category != null) {
      return ref
          .read(getProductsByCategoryProvider)
          .call(category, AppConstants.pageSize, skip);
    }

    return ref.read(getProductsProvider).call(AppConstants.pageSize, skip);
  }
}

final productListProvider =
    AsyncNotifierProvider<ProductListNotifier, ProductListState>(
      ProductListNotifier.new,
    );
