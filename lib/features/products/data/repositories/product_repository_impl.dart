import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/product.dart';
import '../datasources/product_remote_datasource.dart';

abstract class ProductRepository {
  Future<List<Product>> getProducts(int limit, int skip);
  Future<List<Product>> searchProducts(String query, int limit, int skip);
  Future<List<ProductCategory>> getCategories();
  Future<List<Product>> getProductsByCategory(String slug, int limit, int skip);
  Future<Product> getProductDetails(int id);
}

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._dataSource);
  final ProductRemoteDataSource _dataSource;

  @override
  Future<List<Product>> getProducts(int limit, int skip) async {
    try {
      return (await _dataSource.getProducts(
        limit,
        skip,
      )).map((model) => model.toEntity()).toList();
    } on ServerException catch (error) {
      throw ServerException(error.message);
    }
  }

  @override
  Future<List<Product>> searchProducts(
    String query,
    int limit,
    int skip,
  ) async => (await _dataSource.searchProducts(
    query,
    limit,
    skip,
  )).map((model) => model.toEntity()).toList();

  @override
  Future<List<ProductCategory>> getCategories() async =>
      (await _dataSource.getCategories())
          .map((category) => category.toEntity())
          .where((category) => category.slug.isNotEmpty)
          .toList();

  @override
  Future<List<Product>> getProductsByCategory(
    String slug,
    int limit,
    int skip,
  ) async => (await _dataSource.getProductsByCategory(
    slug,
    limit,
    skip,
  )).map((model) => model.toEntity()).toList();

  @override
  Future<Product> getProductDetails(int id) async =>
      (await _dataSource.getProductDetails(id)).toEntity();
}
