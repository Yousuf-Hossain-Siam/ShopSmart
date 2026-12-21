import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/utils/constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/cart_item_model.dart';

class CartLocalDataSource {
  Future<List<CartItemModel>> loadCart() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(AppConstants.cartStorageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) throw const FormatException();
      return decoded
          .whereType<Map>()
          .map(
            (item) => CartItemModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .where((item) => item.productId > 0 && item.quantity > 0)
          .toList();
    } catch (_) {
      await preferences.remove(AppConstants.cartStorageKey);
      throw const CacheException('Saved cart data was invalid');
    }
  }

  Future<void> saveCart(List<CartItemModel> items) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      AppConstants.cartStorageKey,
      jsonEncode(items.map((item) => item.toJson()).toList()),
    );
  }
}
