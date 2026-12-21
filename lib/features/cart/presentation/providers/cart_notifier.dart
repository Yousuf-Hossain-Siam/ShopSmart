import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/usecases.dart';
import '../../../products/domain/entities/product.dart';
import '../../data/datasources/cart_local_datasource.dart';
import '../../data/repositories/cart_repository_impl.dart';
import '../../domain/entities/cart.dart';

final cartLocalDataSourceProvider = Provider<CartLocalDataSource>(
  (ref) => CartLocalDataSource(),
);
final cartRepositoryProvider = Provider<CartRepository>(
  (ref) => CartRepositoryImpl(ref.watch(cartLocalDataSourceProvider)),
);

class CartNotifier extends AsyncNotifier<Cart> {
  @override
  Future<Cart> build() async => ref.read(cartRepositoryProvider).getCart();

  bool get isInitialized => state.hasValue;

  Future<bool> addProduct(Product product) async {
    final current = state.value;
    if (current == null || !product.isAvailable) return false;
    final item = CartItem(
      productId: product.id,
      title: product.title,
      thumbnail: product.thumbnail,
      unitPrice: product.discountedPrice,
      quantity: 1,
      stock: product.stock,
      originalPrice: product.price,
      discountPercentage: product.discountPercentage,
    );
    final updated = AddToCart().call(current, item);
    if (updated.itemCount == current.itemCount) return false;
    await _save(updated);
    return true;
  }

  Future<void> increment(int productId) async {
    final current = state.value;
    if (current == null) return;
    await _save(
      UpdateQuantity().call(
        current,
        productId,
        current.items
                .firstWhere((item) => item.productId == productId)
                .quantity +
            1,
      ),
    );
  }

  Future<void> decrement(int productId) async {
    final current = state.value;
    if (current == null) return;
    final item = current.items.firstWhere(
      (entry) => entry.productId == productId,
    );
    await _save(UpdateQuantity().call(current, productId, item.quantity - 1));
  }

  Future<void> remove(int productId) async {
    final current = state.value;
    if (current == null) return;
    await _save(RemoveFromCart().call(current, productId));
  }

  Future<void> clear() async => _save(const Cart());

  Future<void> _save(Cart cart) async {
    state = AsyncData(cart);
    await ref.read(cartRepositoryProvider).saveCart(cart);
  }
}

final cartProvider = AsyncNotifierProvider<CartNotifier, Cart>(
  CartNotifier.new,
);
