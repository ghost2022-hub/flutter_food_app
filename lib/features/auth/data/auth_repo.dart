import 'dart:io';

import 'package:dio/dio.dart';
import 'package:hungry/core/network/api_error.dart';
import 'package:hungry/core/network/api_exceptions.dart';
import 'package:hungry/core/network/api_service.dart';
import 'package:hungry/core/utils/pref_helper.dart';
import 'package:hungry/features/auth/data/user_model.dart';
import 'package:path/path.dart' as path;

class AuthRepo {
  ApiService apiService = ApiService();
  bool isGuest = false;
  UserModel? _currentUser;

  // login
  Future<UserModel?> login(String email, String password) async {
    try {
      final response = await apiService.post("/login", {
        "email": email,
        'password': password,
      });
      if (response is ApiError) {
        throw response;
      }

      if (response is Map<String, dynamic>) {
        final msg = response["message"];
        final code = response["code"];
        final data = response["data"];

        if (code != 200 && code != 201) {
          throw ApiError(message: msg);
        }
        final user = UserModel.fromJson(response["data"]);
        if (user.token != null) {
          await PrefHelper.saveToken(user.token!);
        }
        isGuest = false;
        _currentUser = user;
        return user;
      } else {
        throw ApiError(message: "UnExpected error From Server.");
      }
    } on DioException catch (e) {
      throw ApiExceptions.exceptionHandler(e);
    } catch (e) {
      throw ApiError(message: e.toString());
    }
  }

  // register
  Future<UserModel?> signUp(String email, String password, String name) async {
    try {
      final response = await apiService.post("/register", {
        "name": name,
        "email": email,
        'password': password,
      });
      if (response is ApiError) {
        throw response;
      }

      if (response is Map<String, dynamic>) {
        final msg = response["message"];
        final code = response["code"];

        if (code != "200" && code != "201") {
          throw ApiError(message: msg ?? "Unknown error");
        }
        final user = UserModel.fromJson(response["data"]);
        if (user.token != null) {
          await PrefHelper.saveToken(user.token!);
        }
        isGuest = false;
        _currentUser = user;
        return user;
      } else {
        throw ApiError(message: "UnExpected Error From Server.");
      }
    } on DioException catch (e) {
      throw ApiExceptions.exceptionHandler(e);
    } catch (e) {
      throw ApiError(message: e.toString());
    }
  }

  // Get Profile Data
  Future<UserModel?> getProfileData() async {
    try {
      final token = await PrefHelper.getToken();
      if (token == null || token == 'guest') {
        return null;
      }
      final response = await apiService.get('/profile');

      return UserModel.fromJson(response['data']);
    } on DioException catch (e) {
      throw ApiExceptions.exceptionHandler(e);
    } catch (e) {
      throw ApiError(message: e.toString());
    }
  }

  // update profile data
  Future<void> updateProfileData(
    String name,
    String email,
    String address,
    String visa,
  ) async {
    try {
      final response = await apiService.post('/update-profile', {
        "name": name,
        "email": email,
        "address": address,
        "Visa": visa,
      });
      if (response is ApiError) {
        throw response;
      }
      final updatedUser = UserModel.fromJson(response['data']);
      _currentUser = updatedUser;
    } on DioException catch (e) {
      throw ApiExceptions.exceptionHandler(e);
    } catch (e) {
      throw ApiError(message: e.toString());
    }
  }

  // update profile image
  Future<String?> uploadProfileImage(File image) async {
    try {
      FormData formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          image.path,
          filename: path.basename(image.path),
        ),
      });

      final response = await apiService.post('/update-profile', formData);

      if (response is ApiError) {
        throw response;
      }

      if (response is Map<String, dynamic>) {
        final msg = response["message"];
        final code = response["code"];
        final data = response["data"];

        if (code != 200 && code != 201) {
          throw ApiError(message: msg);
        }
        final user = UserModel.fromJson(response["data"]);
        if (user.token != null) {
          await PrefHelper.saveToken(user.token!);
        }
        _currentUser = user;
        return user.image;
      } else {
        throw ApiError(message: "UnExpected error From Server.");
      }
    } on DioException catch (e) {
      throw ApiExceptions.exceptionHandler(e);
    } catch (e) {
      throw ApiError(message: e.toString());
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      final response = await apiService.post('/logout', {});
      if (response is ApiError) {
        throw response;
      }

      if (response is Map<String, dynamic>) {
        final msg = response['message'];
        final statusCode = response['code'];
        final data = response['data'];

        if (statusCode == 200 || statusCode == 201) {
          await PrefHelper.clearToken();
        }
        _currentUser = null;
        isGuest = false;
      }
    } on DioException catch (e) {
      throw ApiExceptions.exceptionHandler(e);
    } catch (e) {
      throw ApiError(message: e.toString());
    }
  }

  Future<void> continueAsGuest() async {
    isGuest = true;
    _currentUser = null;
    await PrefHelper.saveToken('guest');
  }

  Future<bool> autoLogin() async {
    final token = await PrefHelper.getToken();
    if (token == null || token == 'guest') {
      return false;
    }
    return true;
  }

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => !isGuest && _currentUser != null;
}
