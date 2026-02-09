import 'package:dio/dio.dart';
import 'package:hungry/core/network/api_exceptions.dart';
import 'package:hungry/core/network/dio_client.dart';

class ApiService {
  DioClient dioClient = DioClient();
  Future<dynamic> get(String endPoint, {dynamic params}) async {
    try {
      final response = await dioClient.dio.get(
        endPoint,
        queryParameters: params,
      );

      return response.data;
    } on DioException catch (e) {
      return ApiExceptions.exceptionHandler(e);
    }
  }

  Future<dynamic> post(String endPoint, dynamic body) async {
    try {
      final response = await dioClient.dio.post(endPoint, data: body);
      return response.data;
    } on DioException catch (e) {
      return ApiExceptions.exceptionHandler(e);
    }
  }

  Future<dynamic> put(String endPoint, dynamic body) async {
    try {
      final response = await dioClient.dio.put(endPoint, data: body);
      return response.data;
    } on DioException catch (e) {
      return ApiExceptions.exceptionHandler(e);
    }
  }

  Future<dynamic> delete(String endPoint, String id) async {
    try {
      final response = await dioClient.dio.delete(endPoint + id);
      return response.data;
    } on DioException catch (e) {
      return ApiExceptions.exceptionHandler(e);
    }
  }
}
