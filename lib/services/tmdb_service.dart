import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class TmdbService {
  static String get _apiKey => dotenv.env['TMDB_API_KEY'] ?? '';
  static const String _baseUrl = 'https://api.themoviedb.org/3';

  static Future<List<Map<String, dynamic>>> searchMovies(String query) async {
    final url = Uri.parse('$_baseUrl/search/movie?api_key=$_apiKey&query=${Uri.encodeQueryComponent(query)}');
    final res = await http.get(url);
    final data = jsonDecode(res.body);
    final List results = data['results'] ?? [];
    return results.take(5).cast<Map<String, dynamic>>().toList();
  }
}