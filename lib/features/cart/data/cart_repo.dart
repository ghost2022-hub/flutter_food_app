import 'package:dio/dio.dart';
import 'package:hungry/core/network/api_error.dart';
import 'package:hungry/core/network/api_exceptions.dart';
import 'package:hungry/core/network/api_service.dart';
import 'package:hungry/features/cart/data/cart_model.dart';

class CartRepo {
  final ApiService _apiService = ApiService();

  Future<void> addToCart(AddToCartRequest cartData) async {
    try {
      final res = await _apiService.post('/cart/add', cartData.toJson());
      if (res is ApiError) {
        throw res;
      }
    } on DioException catch (e) {
      throw ApiExceptions.exceptionHandler(e);
    } catch (e) {
      throw ApiError(message: e.toString());
    }
  }

  Future<CartData> getCartItems() async {
    try {
      final res = await _apiService.get('/cart');
      if (res is ApiError) {
        throw res;
      }
      final cartResponse = CartResponse.fromJson(res);
      final cartData = cartResponse.data;
      return cartData;
    } on DioException catch (e) {
      throw ApiExceptions.exceptionHandler(e);
    } catch (e) {
      throw ApiError(message: e.toString());
    }
  }

  Future<Map<String, dynamic>> deleteCartItem(String id) async {
    try {
      final res = await _apiService.delete("/cart/remove/", id);
      if (res is ApiError) {
        throw res;
      }
      return res;
    } on DioException catch (e) {
      throw ApiExceptions.exceptionHandler(e);
    } catch (e) {
      throw ApiError(message: e.toString());
    }
  }
}
