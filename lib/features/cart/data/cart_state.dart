import 'package:hungry/features/cart/data/cart_model.dart';

class CartState {
  final List<CartItemResponse> items;
  final bool isLoading;
  final String? error;
  final bool isRemoving;

  int get itemCount => items.length;
  double get totalPrice => items.fold(
    0.0,
    (sum, item) => sum + (item.priceAsDouble * item.quantity),
  );

  CartState({
    this.items = const [],
    this.isLoading = false,
    this.error,
    this.isRemoving = false,
  });

  CartState copyWith({
    List<CartItemResponse>? items,
    bool? isLoading,
    String? error,
    double? totalPrice,
    int? itemCount,
    List<int>? quantities,
    bool? isRemoving,
  }) {
    return CartState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isRemoving: isRemoving ?? this.isRemoving,
    );
  }
}
