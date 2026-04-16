import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../core/models/movie.dart';
import '../../core/utils/app_theme.dart';
import '../../providers/favorites_provider.dart';
import '../../widgets/state_views.dart';
import '../details/details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('❤️ Favorites',
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                Consumer<FavoritesProvider>(
                  builder: (_, fav, __) {
                    if (fav.favorites.isEmpty) return const SizedBox.shrink();
                    return TextButton.icon(
                      onPressed: () => _confirmClear(context, fav),
                      icon: const Icon(Icons.delete_outline_rounded,
                          size: 16, color: AppTheme.error),
                      label: const Text('Clear All',
                          style:
                              TextStyle(color: AppTheme.error, fontSize: 13)),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Consumer<FavoritesProvider>(
              builder: (_, fav, __) => Text(
                'Saved in Firebase Firestore ☁️',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppTheme.textMuted),
              ),
            ),
          ),
          Expanded(
            child: Consumer<FavoritesProvider>(
              builder: (_, fav, __) {
                if (fav.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppTheme.accent),
                  );
                }
                if (fav.favorites.isEmpty) {
                  return const EmptyView(
                    title: 'No Favorite Movies',
                    subtitle: 'Browse movies and add ones you love ❤️',
                    icon: Icons.favorite_outline_rounded,
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  itemCount: fav.favorites.length,
                  itemBuilder: (_, i) {
                    final movie = fav.favorites[i];
                    return _FavItem(
                      movie: movie,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => DetailsScreen(movie: movie)),
                      ),
                      onRemove: () => fav.removeFavorite(movie.id),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(
      BuildContext context, FavoritesProvider fav) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surfaceHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Clear Favorites',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text(
            'Are you sure you want to remove all favorite movies?',
            style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear All',
                style: TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );
    if (ok == true) await fav.clearAll();
  }
}

class _FavItem extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  const _FavItem(
      {required this.movie, required this.onTap, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Dismissible(
        key: ValueKey(movie.id),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onRemove(),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: AppTheme.error.withOpacity(0.15),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.error.withOpacity(0.3)),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.delete_outline_rounded,
                  color: AppTheme.error, size: 24),
              SizedBox(height: 4),
              Text('Remove',
                  style: TextStyle(color: AppTheme.error, fontSize: 11)),
            ],
          ),
        ),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            height: 116,
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.cardBorder, width: 0.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: Row(children: [
              // Movie poster
              SizedBox(
                width: 80,
                child: movie.posterUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: movie.posterUrl,
                        fit: BoxFit.cover,
                        height: double.infinity,
                        placeholder: (_, __) =>
                            Container(color: AppTheme.surfaceHigh),
                        errorWidget: (_, __, ___) => Container(
                            color: AppTheme.surfaceHigh,
                            child: const Icon(Icons.movie_outlined,
                                color: AppTheme.textMuted)),
                      )
                    : Container(color: AppTheme.surfaceHigh),
              ),

              // Movie info
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(movie.title,
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            const Icon(Icons.star_rounded,
                                color: AppTheme.accent, size: 14),
                            const SizedBox(width: 4),
                            Text(movie.ratingStr,
                                style: const TextStyle(
                                    color: AppTheme.accent,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13)),
                            const SizedBox(width: 12),
                            Text(movie.year,
                                style: const TextStyle(
                                    color: AppTheme.textMuted, fontSize: 12)),
                          ]),
                          const SizedBox(height: 6),
                          Text(movie.overview,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: AppTheme.textMuted,
                                  fontSize: 11,
                                  height: 1.4)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Remove button
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GestureDetector(
                  onTap: onRemove,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppTheme.error.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: AppTheme.error.withOpacity(0.2), width: 0.5),
                    ),
                    child: const Icon(Icons.favorite_rounded,
                        color: AppTheme.error, size: 15),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
