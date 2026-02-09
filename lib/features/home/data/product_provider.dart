import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hungry/features/home/data/product_model.dart';
import 'package:hungry/features/home/data/product_repo.dart';

final productRepoProvider = Provider<ProductRepo>((ref) {
  return ProductRepo();
});

final productsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final productRepo = ref.watch(productRepoProvider);
  return await productRepo.getProducts();
});
