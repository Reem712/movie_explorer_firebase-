import 'package:cloud_firestore/cloud_firestore.dart';

class Movie {
  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final double rating;
  final String? releaseDate;
  final List<int> genreIds;
  final DateTime? cachedAt;

  const Movie({
    required this.id,
    required this.title,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    required this.rating,
    this.releaseDate,
    this.genreIds = const [],
    this.cachedAt,
  });

  factory Movie.fromTmdbJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] as int,
      title: (json['title'] ?? json['name'] ?? 'Unknown') as String,
      overview: (json['overview'] ?? '') as String,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      rating: ((json['vote_average'] ?? 0.0) as num).toDouble(),
      releaseDate: json['release_date'] as String?,
      genreIds: (json['genre_ids'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          [],
    );
  }

  factory Movie.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Movie(
      id: data['id'] as int,
      title: data['title'] as String,
      overview: (data['overview'] ?? '') as String,
      posterPath: data['posterPath'] as String?,
      backdropPath: data['backdropPath'] as String?,
      rating: ((data['rating'] ?? 0.0) as num).toDouble(),
      releaseDate: data['releaseDate'] as String?,
      genreIds:
          (data['genreIds'] as List<dynamic>?)?.map((e) => e as int).toList() ??
              [],
      cachedAt: (data['cachedAt'] as Timestamp?)?.toDate(),
    );
  }

  factory Movie.fromMap(Map<String, dynamic> data) {
    return Movie(
      id: data['id'] as int,
      title: data['title'] as String,
      overview: (data['overview'] ?? '') as String,
      posterPath: data['posterPath'] as String?,
      backdropPath: data['backdropPath'] as String?,
      rating: ((data['rating'] ?? 0.0) as num).toDouble(),
      releaseDate: data['releaseDate'] as String?,
      genreIds:
          (data['genreIds'] as List<dynamic>?)?.map((e) => e as int).toList() ??
              [],
      cachedAt: (data['cachedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'title': title,
      'overview': overview,
      'posterPath': posterPath,
      'backdropPath': backdropPath,
      'rating': rating,
      'releaseDate': releaseDate,
      'genreIds': genreIds,
      'cachedAt': FieldValue.serverTimestamp(),
    };
  }

  String get posterUrl =>
      posterPath != null ? 'https://image.tmdb.org/t/p/w500$posterPath' : '';
  String get backdropUrl => backdropPath != null
      ? 'https://image.tmdb.org/t/p/w1280$backdropPath'
      : '';
  String get ratingStr => rating.toStringAsFixed(1);
  String get year => releaseDate?.split('-').first ?? 'N/A';

  @override
  bool operator ==(Object other) => other is Movie && other.id == id;
  @override
  int get hashCode => id.hashCode;
}
