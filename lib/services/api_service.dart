import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import 'token_storage.dart';

class ApiService {
  static Future<Map<String, String>> _headers({bool withAuth = true}) async {
    final headers = {'Content-Type': 'application/json'};
    if (withAuth) {
      final token = await TokenStorage.getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Future<http.Response> get(String path) async =>
      http.get(Uri.parse('${ApiConstants.baseUrl}$path'), headers: await _headers());

  static Future<http.Response> post(String path, Map<String, dynamic> body, {bool withAuth = true}) async =>
      http.post(Uri.parse('${ApiConstants.baseUrl}$path'),
          headers: await _headers(withAuth: withAuth), body: jsonEncode(body));

  static Future<http.Response> put(String path, Map<String, dynamic> body) async =>
      http.put(Uri.parse('${ApiConstants.baseUrl}$path'), headers: await _headers(), body: jsonEncode(body));

  static Future<http.Response> delete(String path) async =>
      http.delete(Uri.parse('${ApiConstants.baseUrl}$path'), headers: await _headers());
}