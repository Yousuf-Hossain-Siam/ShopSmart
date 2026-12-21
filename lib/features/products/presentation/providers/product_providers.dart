import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network.dart';
import '../../data/datasources/product_remote_datasource.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases.dart';

final dioClientProvider = Provider<Dio>((ref) => DioClient.instance);
final productRemoteDataSourceProvider = Provider<ProductRemoteDataSource>(
  (ref) => ProductRemoteDataSource(),
);
final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepositoryImpl(ref.watch(productRemoteDataSourceProvider)),
);
final getProductsProvider = Provider<GetProducts>(
  (ref) => GetProducts(ref.watch(productRepositoryProvider)),
);
final searchProductsProvider = Provider<SearchProducts>(
  (ref) => SearchProducts(ref.watch(productRepositoryProvider)),
);
final getCategoriesProvider = Provider<GetCategories>(
  (ref) => GetCategories(ref.watch(productRepositoryProvider)),
);
final getProductsByCategoryProvider = Provider<GetProductsByCategory>(
  (ref) => GetProductsByCategory(ref.watch(productRepositoryProvider)),
);
final getProductDetailsProvider = Provider<GetProductDetails>(
  (ref) => GetProductDetails(ref.watch(productRepositoryProvider)),
);

final featuredProductProvider = FutureProvider<Product>((ref) {
  return ref.watch(getProductDetailsProvider).call(191);
});

class CategoryNotifier extends AsyncNotifier<List<ProductCategory>> {
  @override
  Future<List<ProductCategory>> build() =>
      ref.read(getCategoriesProvider).call();
}

final categoryProvider =
    AsyncNotifierProvider<CategoryNotifier, List<ProductCategory>>(
      CategoryNotifier.new,
    );

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) => state = value;
  void clear() => state = '';
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

class SearchFieldResetNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void reset() => state++;
}

final searchFieldResetProvider =
    NotifierProvider<SearchFieldResetNotifier, int>(
      SearchFieldResetNotifier.new,
    );

final productDetailsProvider = FutureProvider.family<Product, int>(
  (ref, id) => ref.watch(getProductDetailsProvider).call(id),
);
