import '../../cart/domain/entities/cart.dart';
import '../../../core/utils/constants.dart';

class CheckoutTotal {
  const CheckoutTotal({
    required this.subtotal,
    required this.delivery,
    required this.grandTotal,
  });
  final double subtotal;
  final double delivery;
  final double grandTotal;
}

class CalculateCheckout {
  CheckoutTotal call(Cart cart) {
    final subtotal = cart.subtotal;
    const delivery = AppConstants.deliveryCharge;
    return CheckoutTotal(
      subtotal: subtotal,
      delivery: cart.items.isEmpty ? 0 : delivery,
      grandTotal: subtotal + (cart.items.isEmpty ? 0 : delivery),
    );
  }
}
