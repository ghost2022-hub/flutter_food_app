import 'package:dio/dio.dart';
import 'package:hungry/core/network/api_error.dart';
import 'package:hungry/core/network/api_exceptions.dart';
import 'package:hungry/core/network/api_service.dart';
import 'package:hungry/features/product/data/product_details_model.dart';

class ProductDetailsRepo {
  final ApiService _apiService = ApiService();

  Future<List<ProductDetailsModel>> getToppings() async {
    try {
      final response = await _apiService.get('/toppings');
      if (response is ApiError) {
        throw response;
      }
      final json = response as Map<String, dynamic>;

      if (!json.containsKey('data')) {
        throw ApiError(message: 'Invalid API response: missing data field');
      }
      final data = json['data'];
      if (data == null) {
        return [];
      }
      if (data is! List) {
        throw ApiError(message: 'Invlid API response: data is not a list');
      }
      final toppings = <ProductDetailsModel>[];
      for (var item in data) {
        try {
          if (item is Map<String, dynamic>) {
            final topping = ProductDetailsModel.fromJson(item);
            toppings.add(topping);
          } else {
            print("Skipping invalid item: $item");
          }
        } catch (e) {
          print("Error parsing topping item: $e");
        }
      }
      return toppings;
    } on DioException catch (e) {
      throw ApiExceptions.exceptionHandler(e);
    } catch (e) {
      throw ApiError(message: e.toString());
    }
  }

  Future<List<ProductDetailsModel>> getSideOptions() async {
    try {
      final response = await _apiService.get('/side-options');
      if (response is ApiError) {
        throw response;
      }
      final json = response as Map<String, dynamic>;

      if (!json.containsKey('data')) {
        throw ApiError(message: 'Invalid API response: missing data field');
      }
      final data = json['data'];
      if (data == null) {
        return [];
      }
      if (data is! List) {
        throw ApiError(message: 'Invlid API response: data is not a list');
      }
      final sideOptions = <ProductDetailsModel>[];
      for (var item in data) {
        try {
          if (item is Map<String, dynamic>) {
            final topping = ProductDetailsModel.fromJson(item);
            sideOptions.add(topping);
          } else {
            print("Skipping invalid item: $item");
          }
        } catch (e) {
          print("Error parsing topping item: $e");
        }
      }
      return sideOptions;
    } on DioException catch (e) {
      throw ApiExceptions.exceptionHandler(e);
    } catch (e) {
      throw ApiError(message: e.toString());
    }
  }
}
