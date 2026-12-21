import '../../domain/entities/cart.dart';

class CartItemModel {
  const CartItemModel({
    required this.productId,
    required this.title,
    required this.thumbnail,
    required this.unitPrice,
    required this.quantity,
    required this.stock,
    this.originalPrice,
    this.discountPercentage = 0,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final stock = (json['stock'] as num?)?.toInt() ?? 0;
    final quantity = (json['quantity'] as num?)?.toInt() ?? 1;
    return CartItemModel(
      productId: (json['productId'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      thumbnail: json['thumbnail']?.toString() ?? '',
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
      quantity: quantity.clamp(1, stock > 0 ? stock : 1),
      stock: stock,
      originalPrice: (json['originalPrice'] as num?)?.toDouble(),
      discountPercentage: (json['discountPercentage'] as num?)?.toDouble() ?? 0,
    );
  }

  final int productId;
  final String title;
  final String thumbnail;
  final double unitPrice;
  final int quantity;
  final int stock;
  final double? originalPrice;
  final double discountPercentage;

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'title': title,
    'thumbnail': thumbnail,
    'unitPrice': unitPrice,
    'quantity': quantity,
    'stock': stock,
    'originalPrice': originalPrice,
    'discountPercentage': discountPercentage,
  };

  CartItem toEntity() => CartItem(
    productId: productId,
    title: title,
    thumbnail: thumbnail,
    unitPrice: unitPrice,
    quantity: quantity,
    stock: stock,
    originalPrice: originalPrice,
    discountPercentage: discountPercentage,
  );

  factory CartItemModel.fromEntity(CartItem item) => CartItemModel(
    productId: item.productId,
    title: item.title,
    thumbnail: item.thumbnail,
    unitPrice: item.unitPrice,
    quantity: item.quantity,
    stock: item.stock,
    originalPrice: item.originalPrice,
    discountPercentage: item.discountPercentage,
  );
}
