import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/movie.dart';
import '../models/app_user.dart';
import '../utils/constants.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  Future<void> cacheTrendingMovies(List<Movie> movies) async {
    final batch = _db.batch();
    final old = await _db
        .collection(AppConstants.moviesCollection)
        .where('type', isEqualTo: 'trending')
        .get();
    for (final doc in old.docs) {
      batch.delete(doc.reference);
    }
    for (final movie in movies) {
      final ref = _db
          .collection(AppConstants.moviesCollection)
          .doc(movie.id.toString());
      batch.set(ref, {
        ...movie.toFirestore(),
        'type': 'trending',
      });
    }

    await batch.commit();
  }

  Future<List<Movie>> getCachedTrendingMovies() async {
    final snapshot = await _db
        .collection(AppConstants.moviesCollection)
        .where('type', isEqualTo: 'trending')
        .orderBy('rating', descending: true)
        .get();

    return snapshot.docs.map((doc) => Movie.fromMap(doc.data())).toList();
  }

  Future<void> cacheSearchResults(String query, List<Movie> movies) async {
    final batch = _db.batch();

    for (final movie in movies) {
      final ref = _db
          .collection(AppConstants.moviesCollection)
          .doc(movie.id.toString());
      batch.set(
          ref,
          {
            ...movie.toFirestore(),
            'type': 'search',
            'searchQuery': query.toLowerCase(),
          },
          SetOptions(merge: true));
    }

    await batch.commit();
  }

  Future<List<Movie>> getCachedSearchResults(String query) async {
    final snapshot = await _db
        .collection(AppConstants.moviesCollection)
        .where('searchQuery', isEqualTo: query.toLowerCase())
        .get();

    return snapshot.docs.map((doc) => Movie.fromMap(doc.data())).toList();
  }

  Stream<List<Movie>> favoritesStream(String userId) {
    return _db
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection(AppConstants.favoritesCollection)
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Movie.fromMap(doc.data())).toList());
  }

  Future<List<Movie>> getFavorites(String userId) async {
    final snapshot = await _db
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection(AppConstants.favoritesCollection)
        .orderBy('addedAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => Movie.fromMap(doc.data())).toList();
  }

  Future<void> addFavorite(String userId, Movie movie) async {
    await _db
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection(AppConstants.favoritesCollection)
        .doc(movie.id.toString())
        .set({
      ...movie.toFirestore(),
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFavorite(String userId, int movieId) async {
    await _db
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection(AppConstants.favoritesCollection)
        .doc(movieId.toString())
        .delete();
  }

  Stream<bool> isFavoriteStream(String userId, int movieId) {
    return _db
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection(AppConstants.favoritesCollection)
        .doc(movieId.toString())
        .snapshots()
        .map((doc) => doc.exists);
  }

  Future<void> clearFavorites(String userId) async {
    final snapshot = await _db
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection(AppConstants.favoritesCollection)
        .get();

    final batch = _db.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<AppUser?> getUser(String uid) async {
    final doc =
        await _db.collection(AppConstants.usersCollection).doc(uid).get();
    if (!doc.exists) return null;
    return AppUser.fromFirestore(doc);
  }

  Stream<AppUser?> userStream(String uid) {
    return _db
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? AppUser.fromFirestore(doc) : null);
  }
}
