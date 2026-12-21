import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/constants.dart';
import '../../domain/entities/product.dart';
import 'product_providers.dart';

enum ProductFilter { all, search, category }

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
  });
  final List<Product> products;
  final int skip;
  final bool hasMore;
  final bool isLoadingMore;
  final String? paginationError;
  final ProductFilter filter;
  final String query;
  final String? category;

  ProductListState copyWith({
    List<Product>? products,
    int? skip,
    bool? hasMore,
    bool? isLoadingMore,
    Object? paginationError = _unset,
    ProductFilter? filter,
    String? query,
    Object? category = _unset,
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
  );
}

const _unset = Object();

class ProductListNotifier extends AsyncNotifier<ProductListState> {
  Timer? _searchTimer;
  int _generation = 0;
  bool _requestInProgress = false;

  @override
  Future<ProductListState> build() async {
    ref.onDispose(() {
      _searchTimer?.cancel();
      _generation++;
    });
    return _loadFirst(ProductFilter.all, '', null);
  }

  Future<void> refresh() async => _loadFirst(
    state.value?.filter ?? ProductFilter.all,
    state.value?.query ?? '',
    state.value?.category,
  );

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
      state = AsyncData(
        current.copyWith(
          products: [...current.products, ...page],
          skip: nextSkip,
          hasMore: page.length >= AppConstants.pageSize,
          isLoadingMore: false,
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
        );
      }
      final result = ProductListState(
        products: page,
        skip: 0,
        hasMore: page.length >= AppConstants.pageSize,
        filter: filter,
        query: query,
        category: category,
      );
      state = AsyncData(result);
      return result;
    } catch (error) {
      if (generation == _generation) {
        state = AsyncError(error, StackTrace.current);
      }
      return ProductListState(filter: filter, query: query, category: category);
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
