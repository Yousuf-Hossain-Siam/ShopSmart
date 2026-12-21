import '../../domain/entities/cart.dart';
import '../datasources/cart_local_datasource.dart';
import '../models/cart_item_model.dart';

abstract class CartRepository {
  Future<Cart> getCart();
  Future<void> saveCart(Cart cart);
}

class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl(this.dataSource);
  final CartLocalDataSource dataSource;

  @override
  Future<Cart> getCart() async => Cart(
    (await dataSource.loadCart()).map((item) => item.toEntity()).toList(),
  );

  @override
  Future<void> saveCart(Cart cart) =>
      dataSource.saveCart(cart.items.map(CartItemModel.fromEntity).toList());
}
