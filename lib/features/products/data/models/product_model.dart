import '../../domain/entities/product.dart';

double _double(dynamic value, [double fallback = 0]) => value is num
    ? value.toDouble()
    : double.tryParse(value?.toString() ?? '') ?? fallback;
int _int(dynamic value, [int fallback = 0]) => value is num
    ? value.toInt()
    : int.tryParse(value?.toString() ?? '') ?? fallback;

class ProductModel {
  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.tags,
    required this.brand,
    required this.sku,
    required this.weight,
    required this.dimensions,
    required this.warrantyInformation,
    required this.shippingInformation,
    required this.availabilityStatus,
    required this.reviews,
    required this.returnPolicy,
    required this.minimumOrderQuantity,
    required this.thumbnail,
    required this.images,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawDimensions = json['dimensions'] is Map
        ? Map<String, dynamic>.from(json['dimensions'] as Map)
        : <String, dynamic>{};
    final rawReviews = json['reviews'] is List
        ? json['reviews'] as List
        : const [];
    final rawTags = json['tags'] is List ? json['tags'] as List : const [];
    final rawImages = json['images'] is List
        ? json['images'] as List
        : const [];
    return ProductModel(
      id: _int(json['id']),
      title: json['title']?.toString() ?? 'Untitled product',
      description:
          json['description']?.toString() ?? 'No description available.',
      category: json['category']?.toString() ?? '',
      price: _double(json['price']),
      discountPercentage: _double(json['discountPercentage']),
      rating: _double(json['rating']),
      stock: _int(json['stock']),
      tags: rawTags.map((value) => value.toString()).toList(),
      brand: json['brand']?.toString() ?? '',
      sku: json['sku']?.toString() ?? '',
      weight: _double(json['weight']),
      dimensions: ProductDimensions(
        width: _double(rawDimensions['width']),
        height: _double(rawDimensions['height']),
        depth: _double(rawDimensions['depth']),
      ),
      warrantyInformation: json['warrantyInformation']?.toString() ?? '',
      shippingInformation: json['shippingInformation']?.toString() ?? '',
      availabilityStatus:
          json['availabilityStatus']?.toString() ??
          (_int(json['stock']) > 0 ? 'In Stock' : 'Out of Stock'),
      reviews: rawReviews.whereType<Map>().map((value) {
        final map = Map<String, dynamic>.from(value);
        return ProductReview(
          rating: _int(map['rating']),
          comment: map['comment']?.toString() ?? '',
          reviewerName: map['reviewerName']?.toString() ?? '',
        );
      }).toList(),
      returnPolicy: json['returnPolicy']?.toString() ?? '',
      minimumOrderQuantity: _int(json['minimumOrderQuantity'], 1).clamp(1, 999),
      thumbnail: json['thumbnail']?.toString() ?? '',
      images: rawImages
          .map((value) => value.toString())
          .where((value) => value.isNotEmpty)
          .toList(),
    );
  }

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final List<String> tags;
  final String brand;
  final String sku;
  final double weight;
  final ProductDimensions dimensions;
  final String warrantyInformation;
  final String shippingInformation;
  final String availabilityStatus;
  final List<ProductReview> reviews;
  final String returnPolicy;
  final int minimumOrderQuantity;
  final String thumbnail;
  final List<String> images;

  Product toEntity() => Product(
    id: id,
    title: title,
    description: description,
    category: category,
    price: price,
    discountPercentage: discountPercentage,
    rating: rating,
    stock: stock,
    tags: tags,
    brand: brand,
    sku: sku,
    weight: weight,
    dimensions: dimensions,
    warrantyInformation: warrantyInformation,
    shippingInformation: shippingInformation,
    availabilityStatus: availabilityStatus,
    reviews: reviews,
    returnPolicy: returnPolicy,
    minimumOrderQuantity: minimumOrderQuantity,
    thumbnail: thumbnail,
    images: images,
  );
}

class CategoryModel {
  const CategoryModel({
    required this.slug,
    required this.name,
    required this.url,
  });

  factory CategoryModel.fromJson(dynamic json) {
    if (json is String) {
      final name = json
          .split('-')
          .map(
            (word) => word.isEmpty
                ? word
                : '${word[0].toUpperCase()}${word.substring(1)}',
          )
          .join(' ');
      return CategoryModel(slug: json, name: name, url: '');
    }
    final map = json is Map
        ? Map<String, dynamic>.from(json)
        : <String, dynamic>{};
    final slug = map['slug']?.toString() ?? '';
    final name =
        map['name']?.toString() ??
        slug
            .split('-')
            .map(
              (word) => word.isEmpty
                  ? word
                  : '${word[0].toUpperCase()}${word.substring(1)}',
            )
            .join(' ');
    return CategoryModel(
      slug: slug,
      name: name,
      url: map['url']?.toString() ?? '',
    );
  }

  final String slug;
  final String name;
  final String url;

  ProductCategory toEntity() => ProductCategory(slug: slug, name: name);
}
