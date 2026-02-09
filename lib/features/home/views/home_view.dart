import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:hungry/features/home/data/product_model.dart';
import 'package:hungry/features/home/data/product_provider.dart';
import 'package:hungry/features/home/widgets/card_item.dart';
import 'package:hungry/features/home/widgets/food_category.dart';
import 'package:hungry/features/home/widgets/search_field.dart';
import 'package:hungry/features/home/widgets/user_header.dart';
import 'package:hungry/features/product/views/product_details_view.dart';

class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  List<String> category = ['All', 'Combo', 'Sliders', 'Classic'];
  int selectedIndex = 0;
  late TextEditingController searchController;
  String searchQuery = '';

  @override
  void initState() {
    searchController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Filter products based on search query
  List<ProductModel> filterProducts(List<ProductModel> products, String query) {
    if (query.isEmpty) return products;
    return products
        .where(
          (product) => product.name.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final productsAsync = ref.watch(productsProvider);

    return productsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Error: $error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.invalidate(productsProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
      data: (products) {
        // Filter products based on search query
        final displayProducts = filterProducts(products, searchQuery);

        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            body: CustomScrollView(
              slivers: [
                // header
                SliverAppBar(
                  backgroundColor: Colors.white,
                  toolbarHeight: 160,
                  elevation: 0,
                  pinned: true,
                  scrolledUnderElevation: 0,
                  automaticallyImplyLeading: false,
                  flexibleSpace: Padding(
                    padding: const EdgeInsets.only(
                      top: 70,
                      left: 15,
                      right: 15,
                    ),
                    child: Column(
                      children: [
                        const UserHeader(),
                        const Gap(10),
                        SearchField(
                          controller: searchController,
                          onChanged: (value) {
                            setState(() {
                              searchQuery = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                // search + category
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 10,
                    ),
                    child: FoodCategory(
                      selectedIndex: selectedIndex,
                      category: category,
                    ),
                  ),
                ),

                // Show results count when searching
                if (searchQuery.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Text(
                        'Found ${displayProducts.length} results for "$searchQuery"',
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                    ),
                  ),

                // gridview
                SliverPadding(
                  padding: EdgeInsets.only(
                    bottom:
                        MediaQuery.of(context).padding.bottom +
                        kBottomNavigationBarHeight,
                    left: 10,
                    right: 10,
                  ),
                  sliver: displayProducts.isEmpty
                      ? SliverToBoxAdapter(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 50),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.search_off,
                                    size: 64,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    searchQuery.isEmpty
                                        ? 'No products available'
                                        : 'No results for "$searchQuery"',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 16,
                                    ),
                                  ),
                                  if (searchQuery.isNotEmpty)
                                    TextButton(
                                      onPressed: () {
                                        setState(() {
                                          searchQuery = '';
                                          searchController.clear();
                                        });
                                      },
                                      child: const Text('Clear search'),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : SliverGrid(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final product = displayProducts[index];

                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ProductDetailsView(
                                      image: product.image,
                                      productId: product.id,
                                      productPrice: product.price,
                                      // Pass the whole product
                                    ),
                                  ),
                                );
                              },
                              child: CardItem(
                                image: product.image,
                                text: product.name,
                                desc: product.desc,
                                rate: product.rate,
                              ),
                            );
                          }, childCount: displayProducts.length),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: (width <= 600) ? 2 : 6,
                                childAspectRatio: 0.7,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                              ),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
