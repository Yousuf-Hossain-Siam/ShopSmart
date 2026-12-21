class CartItem {
  const CartItem({
    required this.productId,
    required this.title,
    required this.thumbnail,
    required this.unitPrice,
    required this.quantity,
    required this.stock,
    this.originalPrice,
    this.discountPercentage = 0,
  });
  final int productId;
  final String title;
  final String thumbnail;
  final double unitPrice;
  final int quantity;
  final int stock;
  final double? originalPrice;
  final double discountPercentage;

  double get lineTotal => unitPrice * quantity;
  double get undiscountedLineTotal => (originalPrice ?? unitPrice) * quantity;

  CartItem copyWith({int? quantity}) => CartItem(
    productId: productId,
    title: title,
    thumbnail: thumbnail,
    unitPrice: unitPrice,
    quantity: quantity ?? this.quantity,
    stock: stock,
    originalPrice: originalPrice,
    discountPercentage: discountPercentage,
  );
}

class Cart {
  const Cart([this.items = const []]);
  final List<CartItem> items;
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal => items.fold(0, (sum, item) => sum + item.lineTotal);
}
