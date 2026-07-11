import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/providers/app_providers.dart';
import '../../data/models/cart_item_model.dart';

/// Shopping cart, persisted in SharedPreferences.
class CartNotifier extends Notifier<List<CartItemModel>> {
  @override
  List<CartItemModel> build() {
    final raw = ref
        .read(sharedPreferencesProvider)
        .getString(PrefKeys.cartItems);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on FormatException {
      return [];
    }
  }

  Future<void> _persist() {
    final raw = jsonEncode(state.map((e) => e.toJson()).toList());
    return ref
        .read(sharedPreferencesProvider)
        .setString(PrefKeys.cartItems, raw);
  }

  Future<void> add(CartItemModel item) async {
    final index = state.indexWhere((e) => e.key == item.key);
    if (index >= 0) {
      final merged = state[index].copyWith(
        quantity: state[index].quantity + item.quantity,
      );
      state = [...state]..[index] = merged;
    } else {
      state = [...state, item];
    }
    await _persist();
  }

  Future<void> updateQuantity(String key, int quantity) async {
    if (quantity <= 0) {
      return remove(key);
    }
    state = [
      for (final item in state)
        if (item.key == key) item.copyWith(quantity: quantity) else item,
    ];
    await _persist();
  }

  Future<void> remove(String key) async {
    state = state.where((e) => e.key != key).toList();
    await _persist();
  }

  Future<void> clear() async {
    state = [];
    await _persist();
  }
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItemModel>>(
  CartNotifier.new,
);

/// Total item count, shown as the badge on the cart tab.
final cartCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).fold(0, (sum, item) => sum + item.quantity);
});

final cartSubtotalProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).fold(0, (sum, item) => sum + item.lineTotal);
});
