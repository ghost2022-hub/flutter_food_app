import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:hungry/core/constants/app_colors.dart';
import 'package:hungry/features/cart/data/cart_provider.dart';
import 'package:hungry/shared/custom_text.dart';

class CartItem extends ConsumerWidget {
  const CartItem({
    super.key,
    required this.image,
    required this.title,
    required this.subtitle,
    this.onIncrement,
    this.onDecrement,
    this.onRemove,
    required this.quantity,
  });

  final String image;
  final String title;
  final String subtitle;
  final int quantity;
  final Function()? onIncrement;
  final Function()? onDecrement;
  final Function()? onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartState = ref.watch(cartProvider);
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 10.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.network(image, width: 100),
                SizedBox(
                  width: 150,
                  height: 30,
                  child: CustomText(text: title, weight: FontWeight.bold),
                ),
                CustomText(text: subtitle),
              ],
            ),
            Spacer(),
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: onIncrement,
                      child: CircleAvatar(
                        backgroundColor: AppColors.primaryColor,
                        child: Icon(CupertinoIcons.add, color: Colors.white),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: CustomText(
                        text: quantity.toString(),
                        size: 20,
                        weight: FontWeight.bold,
                      ),
                    ),
                    GestureDetector(
                      onTap: onDecrement,
                      child: CircleAvatar(
                        backgroundColor: AppColors.primaryColor,
                        child: Icon(CupertinoIcons.minus, color: Colors.white),
                      ),
                    ),
                  ],
                ),
                Gap(30),
                GestureDetector(
                  onTap: onRemove,
                  child: Container(
                    width: 130,
                    height: 45,
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: cartState.isRemoving
                          ? CupertinoActivityIndicator(color: Colors.white)
                          : CustomText(
                              text: 'Remove',
                              color: Colors.white,
                              weight: FontWeight.bold,
                              size: 16,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
