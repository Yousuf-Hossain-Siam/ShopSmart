class ProductReview {
  const ProductReview({
    required this.rating,
    required this.comment,
    required this.reviewerName,
  });
  final int rating;
  final String comment;
  final String reviewerName;
}

class ProductDimensions {
  const ProductDimensions({
    required this.width,
    required this.height,
    required this.depth,
  });
  final double width;
  final double height;
  final double depth;
}

class Product {
  const Product({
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

  double get discountedPrice => price * (1 - discountPercentage / 100);
  bool get isAvailable =>
      stock > 0 && availabilityStatus.toLowerCase() != 'out of stock';
}

class ProductCategory {
  const ProductCategory({required this.slug, required this.name});

  final String slug;
  final String name;
}
