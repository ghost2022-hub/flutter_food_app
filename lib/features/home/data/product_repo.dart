import 'package:dio/dio.dart';
import 'package:hungry/core/network/api_error.dart';
import 'package:hungry/core/network/api_exceptions.dart';
import 'package:hungry/core/network/api_service.dart';
import 'package:hungry/features/home/data/product_model.dart';

class ProductRepo {
  final ApiService _apiService = ApiService();

  // get product
  Future<List<ProductModel>> getProducts() async {
    try {
      final response = await _apiService.get('/products');

      // Handle ApiError response type
      if (response is ApiError) {
        throw response;
      }

      // Parse response
      final json = response as Map<String, dynamic>;

      // Validate API response structure
      if (!json.containsKey('data')) {
        throw ApiError(message: 'Invalid API response: missing data field');
      }

      final data = json['data'];

      // Handle empty/null data
      if (data == null) {
        return [];
      }

      // Ensure data is a List
      if (data is! List) {
        throw ApiError(message: 'Invalid API response: data is not a list');
      }

      // Parse products safely
      final products = <ProductModel>[];

      for (var item in data) {
        try {
          if (item is Map<String, dynamic>) {
            final product = ProductModel.fromJson(item);
            products.add(product);
          } else {
            print('Skipping invalid item: $item');
          }
        } catch (e) {
          print('Error parsing product item: $e');
          // Continue with other items
        }
      }

      return products;
    } on DioException catch (e) {
      throw ApiExceptions.exceptionHandler(e);
    } catch (e) {
      throw ApiError(message: 'Failed to fetch products: ${e.toString()}');
    }
  }

  // search

  //category
}
