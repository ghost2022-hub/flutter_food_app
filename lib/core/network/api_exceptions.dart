import 'package:dio/dio.dart';
import 'package:hungry/core/network/api_error.dart';

class ApiExceptions {
  static ApiError exceptionHandler(DioException exception) {
    final statusCode = exception.response?.statusCode;
    final data = exception.response?.data;

    if (statusCode != null) {
      if (data is Map<String, dynamic> && data['message'] != null) {
        return ApiError(
          message: data['message'],
          statusCode: statusCode.toString(),
        );
      }
    }

    if (statusCode == 302) {
      return ApiError(message: 'This Email is Already taken.');
    }

    switch (exception.type) {
      case DioException.connectionError:
        return ApiError(message: "Bad Connection");
      case DioExceptionType.connectionTimeout:
        return ApiError(
          message: "Connection timeout, Please check your internet connection",
        );
      case DioExceptionType.sendTimeout:
        return ApiError(message: "Request timeout, Please try again.");
      case DioExceptionType.receiveTimeout:
        return ApiError(message: "Response timeout, Pleaes try again.");
      default:
        return ApiError(
          message: "An unexpected error occurred, please try again.",
        );
    }
  }
}
