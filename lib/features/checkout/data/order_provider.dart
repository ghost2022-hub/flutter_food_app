import 'package:flutter_riverpod/legacy.dart';
import 'package:hungry/features/checkout/data/order_repo.dart';
import 'package:hungry/features/checkout/data/order_state.dart';

class OrderNotifier extends StateNotifier<OrderState> {
  final OrderRepo orderRepo;
  OrderNotifier(this.orderRepo) : super(OrderState(isLoading: true));

  Future<void> getOrders() async {
    try {
      state = state.copyWith(isLoading: true);
      final res = await orderRepo.getOrders();
      final items = res.data;
      state = state.copyWith(isLoading: false, items: items);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final orderProvider = StateNotifierProvider<OrderNotifier, OrderState>((ref) {
  return OrderNotifier(OrderRepo());
});
