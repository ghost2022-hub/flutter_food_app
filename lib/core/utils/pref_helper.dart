import 'package:shared_preferences/shared_preferences.dart';

class PrefHelper {
  static final String tokenKey = "auth-token";

  static Future<void> saveToken(String token) async {
    final instance = await SharedPreferences.getInstance();
    instance.setString(tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(tokenKey);
    return token;
  }

  static Future<void> clearToken() async {
    final instance = await SharedPreferences.getInstance();
    instance.remove(tokenKey);
  }
}
