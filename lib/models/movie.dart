class Movie {
  final String? id;
  final String title;
  final String description;
  final String genre;
  final int releaseYear;
  final String posterUrl;
  final int rating;
  final String status; // 'unwatched' | 'watching' | 'watched'

  Movie({
    this.id,
    required this.title,
    required this.description,
    required this.genre,
    required this.releaseYear,
    required this.posterUrl,
    required this.rating,
    required this.status,
  });

  factory Movie.fromJson(Map<String, dynamic> json) => Movie(
        id: json['id'] ?? json['_id'],
        title: json['title'] ?? '',
        description: json['description'] ?? '',
        genre: json['genre'] ?? '',
        releaseYear: json['release_year'] ?? 0,
        posterUrl: json['poster_url'] ?? '',
        rating: json['rating'] ?? 1,
        status: json['status'] ?? 'unwatched',
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'genre': genre,
        'release_year': releaseYear,
        'poster_url': posterUrl,
        'rating': rating,
        'status': status,
      };
}