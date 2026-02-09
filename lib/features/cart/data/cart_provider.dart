import 'package:flutter_riverpod/legacy.dart';
import 'package:hungry/features/cart/data/cart_model.dart';
import 'package:hungry/features/cart/data/cart_repo.dart';
import 'package:hungry/features/cart/data/cart_state.dart';

class CartNotifier extends StateNotifier<CartState> {
  final CartRepo cartRepo;

  CartNotifier(this.cartRepo) : super(CartState(isLoading: true));

  Future<void> getCartData() async {
    try {
      state = state.copyWith(isRemoving: false, isLoading: true, error: null);
      final data = await cartRepo.getCartItems();
      final items = data.items;
      final quantities = List.generate(
        items.length,
        (index) => items[index].quantity,
      );
      state = state.copyWith(
        isLoading: false,
        items: items,
        quantities: quantities,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteCartItem(String id) async {
    try {
      state = state.copyWith(isRemoving: true, error: null);
      await cartRepo.deleteCartItem(id);
      getCartData();
    } catch (e) {
      state = state.copyWith(isRemoving: false, error: e.toString());
    }
  }

  void increamentQuantity(int itemIndex) {
    final items = List<CartItemResponse>.from(state.items);
    if (itemIndex < items.length) {
      final oldItem = items[itemIndex];
      final newItem = oldItem.copyWith(quantity: oldItem.quantity + 1);
      items[itemIndex] = newItem;
      state = state.copyWith(items: items);
    }
  }

  void decrementQuantity(int itemIndex) {
    final items = List<CartItemResponse>.from(state.items);
    if (itemIndex < items.length) {
      final oldItem = items[itemIndex];
      final newItem = oldItem.copyWith(quantity: oldItem.quantity - 1);
      items[itemIndex] = newItem;
      state = state.copyWith(items: items);
    }
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier(CartRepo());
});
