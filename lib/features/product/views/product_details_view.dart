import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:hungry/core/network/api_error.dart';
import 'package:hungry/features/cart/data/cart_model.dart';
import 'package:hungry/features/cart/data/cart_repo.dart';
import 'package:hungry/features/product/data/product_details_model.dart';
import 'package:hungry/features/product/data/product_details_repo.dart';
import 'package:hungry/features/product/widgets/topping_card.dart';
import 'package:hungry/features/product/widgets/spicy_slider.dart';
import 'package:hungry/shared/custom_btn.dart';
import 'package:hungry/shared/custom_text.dart';

class ProductDetailsView extends StatefulWidget {
  ProductDetailsView({
    super.key,
    required this.image,
    required this.productPrice,
    required this.productId,
  });

  String image;
  int productId;
  String productPrice;

  @override
  State<ProductDetailsView> createState() => _ProductDetailsViewState();
}

class _ProductDetailsViewState extends State<ProductDetailsView> {
  double spicyValue = 0.5;
  ProductDetailsRepo productDetailsRepo = ProductDetailsRepo();
  List<ProductDetailsModel>? toppings;
  List<ProductDetailsModel>? sideOptions;
  bool isLoadingToppings = true;
  bool isLoadingSideOptions = true;
  bool isLoadingAddToCart = false;
  List<int> selectedToppings = [];
  List<int> selectedSideOptions = [];

  Future<void> getToppings() async {
    final response = await productDetailsRepo.getToppings();
    toppings = response;
    setState(() {
      isLoadingToppings = false;
    });
  }

  Future<void> getSideOptions() async {
    final response = await productDetailsRepo.getSideOptions();
    sideOptions = response;
    setState(() {
      isLoadingSideOptions = false;
    });
  }

  // cart Function
  CartRepo cartRepo = CartRepo();

  void _addToCart() async {
    setState(() {
      isLoadingAddToCart = true;
    });
    try {
      final cartItem = CartItemRequest(
        productId: widget.productId,
        quantity: 1,
        spicy: spicyValue,
        sideOptions: selectedSideOptions,
        toppings: selectedToppings,
      );

      await cartRepo.addToCart(AddToCartRequest(items: [cartItem]));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Add to cart successfully")));
      setState(() {
        isLoadingAddToCart = false;
      });
    } catch (e) {
      setState(() {
        isLoadingAddToCart = false;
      });
      throw ApiError(message: e.toString());
    }
  }

  @override
  void initState() {
    getToppings();
    getSideOptions();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.only(top: 5, left: 10, right: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SpicySlider(
                  image: widget.image,
                  value: spicyValue,
                  onChanged: (newValue) {
                    setState(() => spicyValue = newValue);
                  },
                ),

                Gap(20),
                CustomText(text: 'Toppings', weight: FontWeight.bold, size: 18),
                Gap(10),

                // toppings list
                SizedBox(
                  height: 125,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,

                    itemBuilder: (context, index) {
                      final topping = toppings?[index];
                      final id = toppings?[index].id;
                      final isSelected = selectedToppings.contains(id);
                      if (toppings == null) {
                        return CupertinoActivityIndicator();
                      } else {
                        return ToppingCard(
                          color: isSelected
                              ? Colors.green.shade100
                              : Colors.white,
                          image: topping!.image,
                          title: topping.name,
                          onAdd: () {
                            final id = topping.id;
                            setState(() {
                              if (isSelected) {
                                selectedToppings.remove(id);
                              } else {
                                selectedToppings.add(id);
                              }
                            });
                          },
                        );
                      }
                    },

                    separatorBuilder: (context, index) => Gap(25),
                    itemCount: (toppings != null) ? toppings!.length : 4,
                  ),
                ),
                Gap(20),
                CustomText(
                  text: 'Side options',
                  weight: FontWeight.bold,
                  size: 18,
                ),
                Gap(10),

                // toppings list
                SizedBox(
                  height: 125,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      final sideOption = sideOptions?[index];
                      final id = sideOptions?[index].id;
                      final isSelected = selectedSideOptions.contains(id);
                      if (sideOptions == null) {
                        return CupertinoActivityIndicator();
                      } else {
                        return ToppingCard(
                          color: isSelected
                              ? Colors.green.shade100
                              : Colors.white,
                          image: sideOption!.image,
                          title: sideOption.name,
                          onAdd: () {
                            final id = sideOption.id;
                            setState(() {
                              if (isSelected) {
                                selectedSideOptions.remove(id);
                              } else {
                                selectedSideOptions.add(id);
                              }
                            });
                          },
                        );
                      }
                    },

                    separatorBuilder: (context, index) => Gap(25),
                    itemCount: (sideOptions != null) ? sideOptions!.length : 4,
                  ),
                ),
                Gap(80),
              ],
            ),
          ),
        ),
      ),
      bottomSheet: Container(
        height: 120,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              spreadRadius: 2,
              blurRadius: 7,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  CustomText(text: 'Total', size: 16, weight: FontWeight.bold),
                  CustomText(
                    text: '\$${widget.productPrice}',
                    color: Colors.black,
                    size: 24,
                    weight: FontWeight.bold,
                  ),
                ],
              ),
              Spacer(),
              CustomBtn(
                text: 'Add to Cart',
                widget: isLoadingAddToCart
                    ? CupertinoActivityIndicator(color: Colors.white)
                    : Icon(
                        CupertinoIcons.cart_badge_plus,
                        color: Colors.white,
                        size: 30,
                      ),
                gap: 10,
                onTap: _addToCart,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
