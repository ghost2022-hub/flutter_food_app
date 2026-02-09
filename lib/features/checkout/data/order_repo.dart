import 'package:dio/dio.dart';
import 'package:hungry/core/network/api_error.dart';
import 'package:hungry/core/network/api_exceptions.dart';
import 'package:hungry/core/network/api_service.dart';
import 'package:hungry/features/checkout/data/order_model.dart';

class OrderRepo {
  final ApiService _apiService = ApiService();

  Future<void> saveOrder(SaveOrderRequest orders) async {
    try {
      final res = await _apiService.post('/orders', orders.toJson());
      if (res is ApiError) {
        throw res;
      }
    } on DioException catch (e) {
      throw ApiExceptions.exceptionHandler(e);
    } on ApiError catch (e) {
      throw ApiError(message: e.toString());
    } catch (e) {
      print("Failed to Save Order : $e");
    }
  }

  Future<OrderResponse> getOrders() async {
    try {
      final res = await _apiService.get("/orders");
      if (res is ApiError) {
        throw res;
      }
      if (res is Map<String, dynamic>) {
        final code = res['code'];
        final message = res['message'];
        if (code == 200 || code == 201) {
          print(message);
          return OrderResponse.fromJson(res);
        } else {
          throw ApiError(message: message ?? 'Unknown error');
        }
      } else {
        throw ApiError(message: 'Unexpected response type: ${res.runtimeType}');
      }
    } on DioException catch (e) {
      throw ApiExceptions.exceptionHandler(e);
    } on ApiError catch (e) {
      throw ApiError(message: e.toString());
    } catch (e) {
      throw ApiError(message: 'Failed to get orders: ${e.toString()}');
    }
  }
}
