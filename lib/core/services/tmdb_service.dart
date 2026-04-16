import 'package:dio/dio.dart';
import '../models/movie.dart';
import '../utils/constants.dart';

class TmdbService {
  static final TmdbService _instance = TmdbService._internal();
  factory TmdbService() => _instance;

  late final Dio _dio;

  TmdbService._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.tmdbBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      queryParameters: {'api_key': AppConstants.tmdbApiKey},
    ));
  }

  Future<List<Movie>> fetchTrending({int page = 1}) async {
    final res = await _dio.get(
      '/trending/movie/day',
      queryParameters: {'page': page},
    );
    final results = res.data['results'] as List<dynamic>;
    return results
        .map((e) => Movie.fromTmdbJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Movie>> searchMovies(String query, {int page = 1}) async {
    if (query.trim().isEmpty) return [];
    final res = await _dio.get(
      '/search/movie',
      queryParameters: {'query': query, 'page': page},
    );
    final results = res.data['results'] as List<dynamic>;
    return results
        .map((e) => Movie.fromTmdbJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Movie?> getMovieDetails(int movieId) async {
    try {
      final res = await _dio.get('/movie/$movieId');
      return Movie.fromTmdbJson(res.data as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}
