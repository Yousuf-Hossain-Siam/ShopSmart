import 'entities/cart.dart';
import '../data/repositories/cart_repository_impl.dart';

class AddToCart {
  Cart call(Cart cart, CartItem item) {
    final index = cart.items.indexWhere(
      (entry) => entry.productId == item.productId,
    );
    if (index == -1) {
      return Cart([
        ...cart.items,
        item.quantity > 0 ? item : item.copyWith(quantity: 1),
      ]);
    }
    final existing = cart.items[index];
    if (existing.quantity >= existing.stock) return cart;
    final items = [...cart.items];
    items[index] = existing.copyWith(quantity: existing.quantity + 1);
    return Cart(items);
  }
}

class RemoveFromCart {
  Cart call(Cart cart, int productId) =>
      Cart(cart.items.where((item) => item.productId != productId).toList());
}

class UpdateQuantity {
  Cart call(Cart cart, int productId, int quantity) {
    if (quantity <= 0) {
      return Cart(
        cart.items.where((item) => item.productId != productId).toList(),
      );
    }
    final items = cart.items.map((item) {
      if (item.productId != productId) return item;
      return item.copyWith(quantity: quantity.clamp(1, item.stock));
    }).toList();
    return Cart(items);
  }
}

class ClearCart {
  const ClearCart();
  Cart call() => const Cart();
}

class GetCart {
  const GetCart(this.repository);
  final CartRepository repository;
  Future<Cart> call() => repository.getCart();
}
