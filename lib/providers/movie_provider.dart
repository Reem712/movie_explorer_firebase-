import 'package:flutter/foundation.dart';
import '../core/models/movie.dart';
import '../core/services/tmdb_service.dart';
import '../core/services/firestore_service.dart';

enum LoadState { initial, loading, loaded, error }

class MovieProvider extends ChangeNotifier {
  final TmdbService _tmdb = TmdbService();
  final FirestoreService _firestore = FirestoreService();

  List<Movie> _trending = [];
  LoadState _trendingState = LoadState.initial;
  String? _trendingError;

  List<Movie> _searchResults = [];
  LoadState _searchState = LoadState.initial;
  String? _searchError;
  String _query = '';

  List<Movie> get trending => _trending;
  LoadState get trendingState => _trendingState;
  String? get trendingError => _trendingError;

  List<Movie> get searchResults => _searchResults;
  LoadState get searchState => _searchState;
  String? get searchError => _searchError;
  String get query => _query;
  bool get isSearching => _query.isNotEmpty;

  Future<void> fetchTrending({bool forceRefresh = false}) async {
    if (_trendingState == LoadState.loading) return;

    _trendingState = LoadState.loading;
    _trendingError = null;
    notifyListeners();

    try {
      if (!forceRefresh) {
        final cached = await _firestore.getCachedTrendingMovies();
        if (cached.isNotEmpty) {
          final cacheAge = cached.first.cachedAt;
          final isStale = cacheAge == null ||
              DateTime.now().difference(cacheAge).inHours >= 1;

          if (!isStale) {
            _trending = cached;
            _trendingState = LoadState.loaded;
            notifyListeners();
            return;
          }
        }
      }

      final movies = await _tmdb.fetchTrending();
      _trending = movies;
      _trendingState = LoadState.loaded;
      notifyListeners();

      _firestore.cacheTrendingMovies(movies).catchError((_) {});
    } catch (e) {
      try {
        final cached = await _firestore.getCachedTrendingMovies();
        if (cached.isNotEmpty) {
          _trending = cached;
          _trendingState = LoadState.loaded;
        } else {
          _trendingError = 'Failed to load movies. Check your connection.';
          _trendingState = LoadState.error;
        }
      } catch (_) {
        _trendingError = 'Failed to load movies. Check your connection.';
        _trendingState = LoadState.error;
      }
      notifyListeners();
    }
  }

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      clearSearch();
      return;
    }

    _query = query.trim();
    _searchState = LoadState.loading;
    _searchError = null;
    notifyListeners();

    try {
      final movies = await _tmdb.searchMovies(query);
      _searchResults = movies;
      _searchState = LoadState.loaded;
      notifyListeners();

      _firestore.cacheSearchResults(query, movies).catchError((_) {});
    } catch (e) {
      try {
        final cached = await _firestore.getCachedSearchResults(query);
        if (cached.isNotEmpty) {
          _searchResults = cached;
          _searchState = LoadState.loaded;
        } else {
          _searchError = 'Search failed. Check your connection.';
          _searchState = LoadState.error;
        }
      } catch (_) {
        _searchError = 'Search failed. Check your connection.';
        _searchState = LoadState.error;
      }
      notifyListeners();
    }
  }

  void clearSearch() {
    _query = '';
    _searchResults = [];
    _searchState = LoadState.initial;
    _searchError = null;
    notifyListeners();
  }

  Future<Movie?> getMovieDetails(int id) async {
    final local =
        [..._trending, ..._searchResults].where((m) => m.id == id).firstOrNull;
    if (local != null) return local;
    return _tmdb.getMovieDetails(id);
  }
}
