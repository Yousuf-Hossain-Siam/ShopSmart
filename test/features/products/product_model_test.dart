import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop_app/features/products/data/models/product_model.dart';

void main() {
  test('ProductModel parses a valid product and optional fields safely', () {
    final product = ProductModel.fromJson({
      'id': 1,
      'title': 'Phone',
      'description': 'A phone',
      'category': 'smartphones',
      'price': 599.99,
      'discountPercentage': 10,
      'rating': 4.5,
      'stock': 8,
      'tags': ['phone'],
      'brand': 'Brand',
      'sku': 'ABC',
      'weight': 1.2,
      'dimensions': {'width': 10, 'height': 20, 'depth': 2},
      'warrantyInformation': null,
      'shippingInformation': 'Ships in 2 days',
      'availabilityStatus': 'In Stock',
      'reviews': [
        {'rating': 5, 'comment': 'Great', 'reviewerName': 'Sam'},
      ],
      'returnPolicy': '30 days',
      'minimumOrderQuantity': null,
      'thumbnail': 'thumb',
      'images': ['image1', null],
    });

    expect(product.id, 1);
    expect(product.title, 'Phone');
    expect(product.price, 599.99);
    expect(product.tags, ['phone']);
    expect(product.dimensions.height, 20);
    expect(product.warrantyInformation, '');
    expect(product.minimumOrderQuantity, 1);
    expect(product.reviews.single.comment, 'Great');
  });

  test('ProductModel uses fallbacks for missing fields', () {
    final product = ProductModel.fromJson(<String, dynamic>{});
    expect(product.title, 'Untitled product');
    expect(product.stock, 0);
    expect(product.thumbnail, '');
  });

  test('CategoryModel preserves the category name returned by the API', () {
    final category = CategoryModel.fromJson({
      'slug': 'mens-shirts',
      'name': 'Mens Shirts',
      'url': 'https://dummyjson.com/products/category/mens-shirts',
    });

    expect(category.toEntity().slug, 'mens-shirts');
    expect(category.toEntity().name, 'Mens Shirts');
  });
}
