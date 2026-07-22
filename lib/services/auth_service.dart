import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import 'api_service.dart';

class AuthService {
  static Future<bool> login(String nim, String password) async {
    final response = await ApiService.post(ApiConfig.loginEndpoint, {
      'nim': nim,
      'password': password,
    });

    if (response['success'] == true) {
      final token = response['data']['token'];
      final user = response['data']['user'];
      await ApiService.saveToken(token);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', user['name'] ?? '');
      await prefs.setString('user_nim', user['nim'] ?? '');
      await prefs.setString('user_role', user['role'] ?? '');
      return true;
    }
    return false;
  }

  static Future<void> logout() async {
    await ApiService.clearToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_name');
    await prefs.remove('user_nim');
    await prefs.remove('user_role');
  }

  static Future<bool> isLoggedIn() async {
    final token = await ApiService.getToken();
    return token != null && token.isNotEmpty;
  }

  static Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_name') ?? '';
  }

  static Future<String> getUserNim() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_nim') ?? '';
  }
}
