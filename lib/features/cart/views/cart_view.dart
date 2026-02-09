import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hungry/core/constants/app_colors.dart';
import 'package:hungry/features/auth/data/auth_repo.dart';
import 'package:hungry/features/cart/data/cart_provider.dart';
import 'package:hungry/features/cart/data/cart_repo.dart';
import 'package:hungry/features/cart/widgets/cart_item.dart';
import 'package:hungry/shared/custom_btn.dart';
import 'package:hungry/shared/custom_text.dart';
import 'package:skeletonizer/skeletonizer.dart';

class CartView extends ConsumerStatefulWidget {
  const CartView({super.key});

  @override
  ConsumerState<CartView> createState() => _CartViewState();
}

class _CartViewState extends ConsumerState<CartView> {
  CartRepo cartRepo = CartRepo();
  AuthRepo authRepo = AuthRepo();
  bool isRemoving = false;
  bool isGuest = false;

  Future<void> autoLogin() async {
    final isLogged = await authRepo.autoLogin();
    if (mounted) {
      setState(() {
        isGuest = !isLogged;
      });
    }
    // getCartData();
    ref.read(cartProvider.notifier).getCartData();
  }

  @override
  void initState() {
    autoLogin();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);

    if (!isGuest) {
      return Skeletonizer(
        enabled: cartState.isLoading,
        child: Scaffold(
          body: Stack(
            children: [
              Padding(
                padding: EdgeInsets.only(
                  bottom:
                      MediaQuery.of(context).padding.bottom +
                      kBottomNavigationBarHeight,
                  top: 50.0,
                  left: 25.0,
                  right: 25.0,
                ),
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 50.0, top: 20),
                  itemCount: cartState.itemCount,
                  itemBuilder: (context, index) {
                    if (cartState.isLoading) {
                      return Center(
                        child: CupertinoActivityIndicator(
                          color: AppColors.primaryColor,
                        ),
                      );
                    }

                    final item = cartState.items[index];
                    return CartItem(
                      image: item.image,
                      title: item.name,
                      subtitle: 'Spicy ${item.spicy}',
                      quantity: cartState.items[index].quantity,
                      onIncrement: () {
                        ref
                            .read(cartProvider.notifier)
                            .increamentQuantity(index);
                      },
                      onDecrement: () {
                        if (cartState.items[index].quantity > 1) {
                          ref
                              .read(cartProvider.notifier)
                              .decrementQuantity(index);
                        }
                      },
                      onRemove: () {
                        ref
                            .read(cartProvider.notifier)
                            .deleteCartItem(item.itemId.toString());
                      },
                    );
                  },
                ),
              ),
              Positioned(
                bottom: 100,
                left: 0,
                right: 0,
                child: Container(
                  height: 100,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 25.0,
                    vertical: 20.0,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      Column(
                        children: [
                          CustomText(
                            text: 'Total',
                            size: 16,
                            weight: FontWeight.bold,
                          ),
                          CustomText(
                            text:
                                '\$${cartState.totalPrice.toStringAsFixed(2)}',
                            color: Colors.black,
                            size: 24,
                            weight: FontWeight.bold,
                          ),
                        ],
                      ),
                      Spacer(),
                      if (!isGuest)
                        CustomBtn(
                          text: 'Checkout',
                          onTap: () {
                            // Navigate to checkout
                            // Navigator.of(context).push(
                            //   MaterialPageRoute(
                            //     builder: (_) => CheckoutView(
                            //       totalPrice: totalPrice,
                            //       cartData: cartData!,
                            //       quantities: quantities,
                            //     ),
                            //   ),
                            // );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      return Center(child: CustomText(text: 'Please Login'));
    }
  }
}
