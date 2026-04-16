import 'dart:async';
import 'package:flutter/foundation.dart';
import '../core/models/movie.dart';
import '../core/services/firestore_service.dart';

class FavoritesProvider extends ChangeNotifier {
  final FirestoreService _firestore = FirestoreService();

  List<Movie> _favorites = [];
  StreamSubscription<List<Movie>>? _subscription;
  bool _isLoading = false;
  String? _userId;

  List<Movie> get favorites => List.unmodifiable(_favorites);
  bool get isLoading => _isLoading;

  bool isFavorite(int movieId) => _favorites.any((m) => m.id == movieId);

  void startListening(String userId) {
    if (_userId == userId) return;
    _userId = userId;

    _subscription?.cancel();
    _isLoading = true;
    notifyListeners();

    _subscription = _firestore.favoritesStream(userId).listen(
      (movies) {
        _favorites = movies;
        _isLoading = false;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
    _favorites = [];
    _userId = null;
    notifyListeners();
  }

  Future<void> toggleFavorite(Movie movie) async {
    if (_userId == null) return;

    if (isFavorite(movie.id)) {
      await _firestore.removeFavorite(_userId!, movie.id);
    } else {
      await _firestore.addFavorite(_userId!, movie);
    }
  }

  Future<void> removeFavorite(int movieId) async {
    if (_userId == null) return;
    await _firestore.removeFavorite(_userId!, movieId);
  }

  Future<void> clearAll() async {
    if (_userId == null) return;
    await _firestore.clearFavorites(_userId!);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
