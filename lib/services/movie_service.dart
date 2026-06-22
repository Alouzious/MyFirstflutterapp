import 'dart:convert';
import 'api_service.dart';
import '../models/movie.dart';

class MovieService {
  static Future<List<Movie>> getAllMovies() async {
    final res = await ApiService.get('/movies');
    final decoded = jsonDecode(res.body);

    List moviesJson;
    if (decoded is List) {
      moviesJson = decoded;
    } else if (decoded is Map) {
      moviesJson = decoded['movies'] ?? decoded['data'] ?? decoded['results'] ?? [];
    } else {
      moviesJson = [];
    }

    return moviesJson.map((j) => Movie.fromJson(j)).toList();
  }

  static Future<Movie> getMovieById(String id) async =>
      Movie.fromJson(jsonDecode((await ApiService.get('/movies/$id')).body));

  static Future<Movie> createMovie(Movie movie) async =>
      Movie.fromJson(jsonDecode((await ApiService.post('/movies', movie.toJson())).body));

  static Future<Movie> updateMovie(String id, Movie movie) async =>
      Movie.fromJson(jsonDecode((await ApiService.put('/movies/$id', movie.toJson())).body));

  static Future<void> deleteMovie(String id) => ApiService.delete('/movies/$id');
}