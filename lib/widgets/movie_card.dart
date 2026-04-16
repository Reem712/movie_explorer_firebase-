import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/models/movie.dart';
import '../core/utils/app_theme.dart';
import '../providers/favorites_provider.dart';

class MovieCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback? onTap;

  const MovieCard({super.key, required this.movie, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.cardBorder, width: 0.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(children: [
                // صورة
                movie.posterUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: movie.posterUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                        placeholder: (_, __) => Container(
                            color: AppTheme.surfaceHigh,
                            child: const Center(
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: AppTheme.accent))),
                        errorWidget: (_, __, ___) => Container(
                            color: AppTheme.surfaceHigh,
                            child: const Icon(Icons.broken_image_outlined,
                                color: AppTheme.textMuted, size: 40)),
                      )
                    : Container(
                        color: AppTheme.surfaceHigh,
                        child: const Icon(Icons.movie_outlined,
                            color: AppTheme.textMuted, size: 40)),

                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.background.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: AppTheme.accent.withOpacity(0.4), width: 0.5),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.star_rounded,
                          color: AppTheme.accent, size: 11),
                      const SizedBox(width: 3),
                      Text(movie.ratingStr,
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.accent)),
                    ]),
                  ),
                ),

                Positioned(
                  top: 4,
                  right: 4,
                  child: Consumer<FavoritesProvider>(
                    builder: (_, fav, __) {
                      final isFav = fav.isFavorite(movie.id);
                      return GestureDetector(
                        onTap: () => fav.toggleFavorite(movie),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppTheme.background.withOpacity(0.75),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color:
                                isFav ? AppTheme.error : AppTheme.textSecondary,
                            size: 17,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(movie.title,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Text(movie.year,
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.textMuted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
