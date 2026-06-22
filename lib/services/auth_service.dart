import 'dart:convert';
import 'api_service.dart';
import 'token_storage.dart';

class AuthService {
  static Future<void> register(String username, String password) async {
    final res = await ApiService.post(
      '/auth/register',
      {'username': username, 'password': password},
      withAuth: false,
    );
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception(jsonDecode(res.body)['message'] ?? 'Registration failed');
    }
  }

  static Future<void> login(String username, String password) async {
    final res = await ApiService.post(
      '/auth/login',
      {'username': username, 'password': password},
      withAuth: false,
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) {
      await TokenStorage.saveToken(data['token']);
    } else {
      throw Exception(data['message'] ?? 'Login failed');
    }
  }

  static Future<void> logout() => TokenStorage.clearToken();

  static Future<bool> isLoggedIn() async => (await TokenStorage.getToken()) != null;
}