import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:hungry/core/constants/app_colors.dart';
import 'package:hungry/features/auth/data/auth_repo.dart';
import 'package:hungry/features/auth/data/user_model.dart';
import 'package:hungry/features/cart/data/cart_model.dart';
import 'package:hungry/features/checkout/data/order_model.dart';
import 'package:hungry/features/checkout/data/order_repo.dart';
import 'package:hungry/features/checkout/widgets/order_details_widget.dart';
import 'package:hungry/shared/custom_btn.dart';
import 'package:hungry/shared/custom_text.dart';

class CheckoutView extends StatefulWidget {
  const CheckoutView({
    super.key,
    required this.totalPrice,
    required this.cartData,
    required this.quantities,
  });

  final double totalPrice;
  final CartData cartData;
  final List<int> quantities;

  @override
  State<CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<CheckoutView> {
  String selectedPaymentMethod = 'Cash';
  bool saveCard = false;
  final double taxes = 3.5;
  final double deliveryFees = 5.0;
  double totalPrice = 0;
  AuthRepo authRepo = AuthRepo();
  UserModel? user;

  OrderRepo orderRepo = OrderRepo();
  List<OrderItemRequest> items = [];

  void calTotalPrice() {
    totalPrice = widget.totalPrice + taxes + deliveryFees;
  }

  Future<void> _loadProfileData() async {
    try {
      final fetchedUser = await authRepo.getProfileData();

      if (mounted) {
        setState(() {
          user = fetchedUser;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load profile: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void getOrderItems() {
    for (int i = 0; i < widget.cartData.items.length; i++) {
      items.add(
        OrderItemRequest(
          productId: widget.cartData.items[i].productId,
          quantity: widget.quantities[i],
          sideOptions: [],
          spicy: widget.cartData.items[i].spicyAsDouble,
          toppings: [],
        ),
      );
    }
  }

  Future<void> saveOrder() async {
    try {
      getOrderItems();
      await orderRepo.saveOrder(SaveOrderRequest(items: items));
    } catch (e) {
      print(e.toString());
    }
  }

  @override
  void initState() {
    calTotalPrice();
    _loadProfileData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Checkout')),
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Gap(10),
              CustomText(
                text: 'Order summary',
                size: 20,
                weight: FontWeight.bold,
                color: Colors.black,
              ),

              Gap(10),
              OrderDetailsWidget(
                order: widget.totalPrice.toString(),
                taxes: taxes.toString(),
                fees: deliveryFees.toString(),
                total: totalPrice.toString(),
              ),

              Gap(80),
              CustomText(
                text: 'Payment methods',
                size: 20,
                weight: FontWeight.bold,
                color: Colors.black,
              ),
              Gap(20),
              ListTile(
                onTap: () {
                  setState(() {
                    selectedPaymentMethod = 'Cash';
                  });
                },
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 5,
                ),
                title: CustomText(
                  text: 'Cash on Delivery',
                  color: Colors.white,
                ),
                leading: Image.asset('assets/icon/cash.png', width: 50),
                tileColor: Color(0xff3C2F2F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                trailing: Radio<String>(
                  activeColor: Colors.white,
                  value: 'Cash',
                  groupValue: selectedPaymentMethod,
                  onChanged: (v) {
                    setState(() {
                      selectedPaymentMethod = v!;
                    });
                  },
                ),
              ),
              Gap(10),
              (user?.visa == null || user!.visa!.isEmpty)
                  ? SizedBox.shrink()
                  : ListTile(
                      onTap: () {
                        setState(() {
                          selectedPaymentMethod = 'Visa';
                        });
                      },
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 5,
                      ),
                      title: CustomText(
                        text: 'Debit card',
                        color: Colors.white,
                      ),
                      subtitle: CustomText(
                        text: user?.visa ?? '**** **** **** 1234',
                        color: Colors.white70,
                        size: 12,
                      ),
                      leading: Image.asset('assets/icon/visa.png', width: 60),
                      tileColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),

                      trailing: Radio<String>(
                        activeColor: Colors.white,
                        value: 'Visa',
                        groupValue: selectedPaymentMethod,
                        onChanged: (v) {
                          setState(() {
                            selectedPaymentMethod = v!;
                          });
                        },
                      ),
                    ),
              Gap(5),
              Row(
                children: [
                  Checkbox(
                    value: saveCard,
                    activeColor: Color(0xffef2a39),
                    onChanged: (value) {
                      setState(() {
                        saveCard = value!;
                      });
                    },
                  ),
                  CustomText(
                    text: 'Save this card for future payments',
                    color: Colors.black,
                  ),
                ],
              ),
              Gap(200),
            ],
          ),
        ),
      ),

      bottomSheet: Container(
        padding: const EdgeInsets.all(15.0),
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
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        height: 120,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                CustomText(text: 'Total', size: 16, weight: FontWeight.bold),
                CustomText(
                  text: '\$$totalPrice',
                  color: Colors.black,
                  size: 24,
                  weight: FontWeight.bold,
                ),
              ],
            ),
            Spacer(),
            CustomBtn(
              text: 'Pay Now',
              onTap: () {
                saveOrder();
                showDialog(
                  context: context,
                  builder: (context) {
                    return Dialog(
                      backgroundColor: Colors.transparent,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 200,
                        ),
                        child: Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircleAvatar(
                                radius: 40,
                                backgroundColor: AppColors.primaryColor,
                                child: Icon(
                                  CupertinoIcons.check_mark,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                              Gap(5),
                              CustomText(
                                text: ' Success!',
                                size: 30,
                                weight: FontWeight.bold,
                                color: AppColors.primaryColor,
                              ),
                              Gap(10),
                              CustomText(
                                text:
                                    'Your payment was successful.\nA receipt for this purchase \nhas been sent to your email. ',
                                size: 15,
                                weight: FontWeight.bold,
                                color: AppColors.primaryColor,
                              ),
                              Gap(20),
                              CustomBtn(
                                width: double.infinity,
                                text: 'Close',
                                onTap: () {
                                  Navigator.of(context).pop();
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
