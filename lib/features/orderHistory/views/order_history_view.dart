import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:hungry/core/constants/app_colors.dart';
import 'package:hungry/features/checkout/data/order_provider.dart';
import 'package:hungry/shared/custom_btn.dart';
import 'package:hungry/shared/custom_text.dart';

class OrderHistoryView extends ConsumerStatefulWidget {
  const OrderHistoryView({super.key});

  @override
  ConsumerState<OrderHistoryView> createState() => _OrderHistoryViewState();
}

class _OrderHistoryViewState extends ConsumerState<OrderHistoryView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(orderProvider.notifier).getOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final orderState = ref.watch(orderProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text('Order History'),
        backgroundColor: AppColors.primaryColor,
      ),
      body: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom,

          top: 25.0,
          left: 25.0,
          right: 25.0,
        ),
        child: ListView.builder(
          padding: const EdgeInsets.only(bottom: 50.0, top: 20),
          itemCount: orderState.items.length,
          itemBuilder: (context, index) {
            final item = orderState.items[index];
            return Card(
              //color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 10,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Image.network(item.productImage, width: 100),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: item.status,
                              weight: FontWeight.bold,
                            ),
                            CustomText(text: 'Price: \$${item.totalPrice}'),
                            CustomText(text: 'Date: ${item.createdAt}'),
                          ],
                        ),
                      ],
                    ),
                    Gap(20),
                    CustomBtn(
                      text: 'Reorder',
                      width: double.infinity,
                      color: Colors.grey[800],
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
