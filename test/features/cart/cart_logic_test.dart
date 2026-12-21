import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop_app/features/cart/domain/usecases.dart';
import 'package:mini_shop_app/features/cart/data/models/cart_item_model.dart';
import 'package:mini_shop_app/features/cart/domain/entities/cart.dart';

void main() {
  const item = CartItem(
    productId: 1,
    title: 'Phone',
    thumbnail: 'thumb',
    unitPrice: 50,
    quantity: 1,
    stock: 3,
  );

  test('cart add, increment, decrement, remove and totals', () {
    var cart = AddToCart().call(const Cart(), item);
    cart = AddToCart().call(cart, item);
    expect(cart.itemCount, 2);
    expect(cart.subtotal, 100);

    cart = UpdateQuantity().call(cart, 1, 3);
    expect(cart.itemCount, 3);
    cart = UpdateQuantity().call(cart, 1, 2);
    expect(cart.itemCount, 2);

    cart = RemoveFromCart().call(cart, 1);
    expect(cart.items, isEmpty);
    expect(cart.subtotal, 0);
  });

  test('quantity does not exceed stock', () {
    final cart = UpdateQuantity().call(const Cart([item]), 1, 99);
    expect(cart.items.single.quantity, 3);
  });

  test('cart serialization preserves API pricing for display', () {
    const apiItem = CartItem(
      productId: 7,
      title: 'API product',
      thumbnail: 'https://example.com/item.png',
      unitPrice: 90,
      quantity: 2,
      stock: 5,
      originalPrice: 100,
      discountPercentage: 10,
    );

    final restored = CartItemModel.fromJson(
      CartItemModel.fromEntity(apiItem).toJson(),
    ).toEntity();

    expect(restored.unitPrice, 90);
    expect(restored.originalPrice, 100);
    expect(restored.discountPercentage, 10);
  });
}
