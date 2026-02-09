import 'package:hungry/features/checkout/data/order_model.dart';

class OrderState {
  final List<OrderItemResponse> items;
  final bool isLoading;
  final bool hasLoaded;
  final String? error;

  OrderState({
    this.items = const [],
    this.isLoading = false,
    this.error,
    this.hasLoaded = false,
  });

  int get itemCount => items.length;

  OrderState copyWith({
    List<OrderItemResponse>? items,
    bool? isLoading,
    bool? hasLoaded,
    String? error,
  }) {
    return OrderState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      error: error ?? this.error,
    );
  }
}
