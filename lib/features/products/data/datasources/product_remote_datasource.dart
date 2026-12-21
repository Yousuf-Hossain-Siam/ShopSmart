import 'package:dio/dio.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/network.dart';
import '../models/product_model.dart';

class ProductRemoteDataSource {
  Future<List<ProductModel>> getProducts(int limit, int skip) =>
      _getList(ApiEndpoints.products, {'limit': limit, 'skip': skip});

  Future<List<ProductModel>> searchProducts(
    String query,
    int limit,
    int skip,
  ) =>
      _getList(ApiEndpoints.search, {'q': query, 'limit': limit, 'skip': skip});

  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await DioClient.instance.get(ApiEndpoints.categories);
      final data = response.data;
      final list = data is List
          ? data
          : (data is Map && data['categories'] is List
                ? data['categories'] as List
                : const []);
      return list.map(CategoryModel.fromJson).toList();
    } on DioException catch (error) {
      throw ServerException(error.message ?? 'Could not load categories');
    } catch (_) {
      throw const ServerException(
        'The server returned an invalid category response',
      );
    }
  }

  Future<List<ProductModel>> getProductsByCategory(
    String slug,
    int limit,
    int skip,
  ) => _getList(ApiEndpoints.category(slug), {'limit': limit, 'skip': skip});

  Future<ProductModel> getProductDetails(int id) async {
    try {
      final response = await DioClient.instance.get(ApiEndpoints.product(id));
      if (response.data is! Map) throw const FormatException();
      return ProductModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } on DioException catch (error) {
      throw ServerException(error.message ?? 'Could not load product details');
    } catch (_) {
      throw const ServerException(
        'The server returned an invalid product response',
      );
    }
  }

  Future<List<ProductModel>> _getList(
    String path,
    Map<String, dynamic> query,
  ) async {
    try {
      final response = await DioClient.instance.get(
        path,
        queryParameters: query,
      );
      final data = response.data;
      if (data is! Map || data['products'] is! List) {
        throw const FormatException();
      }
      return (data['products'] as List)
          .whereType<Map>()
          .map((item) => ProductModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } on DioException catch (error) {
      throw ServerException(error.message ?? 'Could not load products');
    } on FormatException {
      throw const ServerException(
        'The server returned an invalid products response',
      );
    }
  }
}
