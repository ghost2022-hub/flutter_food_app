import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hungry/core/constants/app_colors.dart';
import 'package:hungry/features/auth/views/profile_view.dart';
import 'package:hungry/features/cart/views/cart_view.dart';
import 'package:hungry/features/home/views/home_view.dart';
import 'package:hungry/features/orderHistory/views/order_history_view.dart';

class Root extends StatefulWidget {
  const Root({super.key});

  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> with SingleTickerProviderStateMixin {
  late PageController controller;

  late List<Widget> screens;
  int currentScreen = 0;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      setState(() {
        currentScreen = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        extendBody: true,
        extendBodyBehindAppBar: false,
        body: TabBarView(
          controller: _tabController,
          physics: NeverScrollableScrollPhysics(),
          children: [HomeView(), CartView(), OrderHistoryView(), ProfileView()],
        ),

        bottomNavigationBar: SafeArea(
          child: Container(
            height: 80,

            margin: EdgeInsets.only(bottom: 6, left: 16, right: 16),
            padding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),

            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: BottomNavigationBar(
                items: [
                  BottomNavigationBarItem(
                    label: 'Home',
                    icon: Icon(CupertinoIcons.home),
                  ),
                  BottomNavigationBarItem(
                    label: 'Cart',
                    icon: Icon(CupertinoIcons.cart),
                  ),
                  BottomNavigationBarItem(
                    label: 'Order History',
                    icon: Icon(Icons.local_restaurant_sharp),
                  ),
                  BottomNavigationBarItem(
                    label: 'Profile',
                    icon: Icon(CupertinoIcons.profile_circled),
                  ),
                ],
                currentIndex: currentScreen,
                onTap: (value) {
                  _tabController.animateTo(value);
                },
                type: BottomNavigationBarType.fixed,
                backgroundColor: Colors.transparent,
                elevation: 0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
