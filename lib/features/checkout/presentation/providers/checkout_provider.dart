import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../cart/domain/entities/cart.dart';
import '../../../cart/presentation/providers/cart_notifier.dart';
import '../../domain/usecases.dart';

final checkoutProvider = Provider<CheckoutTotal>((ref) {
  final cart = ref.watch(cartProvider).value ?? const Cart();
  return CalculateCheckout().call(cart);
});
