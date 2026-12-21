import 'entities/product.dart';
import '../data/repositories/product_repository_impl.dart';

class GetProducts {
  const GetProducts(this.repository);
  final ProductRepository repository;
  Future<List<Product>> call(int limit, int skip) =>
      repository.getProducts(limit, skip);
}

class SearchProducts {
  const SearchProducts(this.repository);
  final ProductRepository repository;
  Future<List<Product>> call(String query, int limit, int skip) =>
      repository.searchProducts(query, limit, skip);
}

class GetCategories {
  const GetCategories(this.repository);
  final ProductRepository repository;
  Future<List<ProductCategory>> call() => repository.getCategories();
}

class GetProductsByCategory {
  const GetProductsByCategory(this.repository);
  final ProductRepository repository;
  Future<List<Product>> call(String slug, int limit, int skip) =>
      repository.getProductsByCategory(slug, limit, skip);
}

class GetProductDetails {
  const GetProductDetails(this.repository);
  final ProductRepository repository;
  Future<Product> call(int id) => repository.getProductDetails(id);
}
