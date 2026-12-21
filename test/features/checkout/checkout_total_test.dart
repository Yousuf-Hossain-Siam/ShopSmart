import 'package:flutter_test/flutter_test.dart';
import 'package:mini_shop_app/features/checkout/domain/usecases.dart';
import 'package:mini_shop_app/features/cart/domain/entities/cart.dart';

void main() {
  test('checkout calculates subtotal, delivery and grand total', () {
    const cart = Cart([
      CartItem(
        productId: 1,
        title: 'Phone',
        thumbnail: '',
        unitPrice: 45,
        quantity: 2,
        stock: 5,
      ),
    ]);
    final result = CalculateCheckout().call(cart);
    expect(result.subtotal, 90);
    expect(result.delivery, 5);
    expect(result.grandTotal, 95);
  });

  test('empty cart has no delivery charge', () {
    final result = CalculateCheckout().call(const Cart());
    expect(result.subtotal, 0);
    expect(result.delivery, 0);
    expect(result.grandTotal, 0);
  });
}
