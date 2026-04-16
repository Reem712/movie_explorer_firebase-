import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../core/models/movie.dart';
import '../../core/utils/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorites_provider.dart';

class DetailsScreen extends StatelessWidget {
  final Movie movie;
  const DetailsScreen({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(child: _buildBody(context)),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 380,
      pinned: true,
      stretch: true,
      backgroundColor: AppTheme.background,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.background.withOpacity(0.7),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back_rounded,
                color: AppTheme.textPrimary),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Backdrop image
            movie.backdropUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: movie.backdropUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(color: AppTheme.surface),
                    errorWidget: (_, __, ___) =>
                        Container(color: AppTheme.surface),
                  )
                : Container(
                    color: AppTheme.surface,
                    child: const Icon(Icons.movie_outlined,
                        color: AppTheme.textMuted, size: 80),
                  ),

            // Gradient overlay
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    AppTheme.background.withOpacity(0.5),
                    AppTheme.background.withOpacity(0.9),
                    AppTheme.background,
                  ],
                  stops: const [0, 0.45, 0.75, 1],
                ),
              ),
            ),

            Positioned(
              bottom: 0,
              left: 20,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(movie.title,
                      style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                          height: 1.2)),
                  const SizedBox(height: 10),
                  Row(children: [
                    _Chip(
                        icon: Icons.star_rounded,
                        label: movie.ratingStr,
                        color: AppTheme.accent),
                    const SizedBox(width: 10),
                    if (movie.year != 'N/A')
                      _Chip(
                          icon: Icons.calendar_today_outlined,
                          label: movie.year,
                          color: AppTheme.textSecondary),
                  ]),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Favorites button
          Consumer2<AuthProvider, FavoritesProvider>(
            builder: (_, auth, fav, __) {
              final isFav = fav.isFavorite(movie.id);
              return SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: auth.user == null
                      ? null
                      : () async {
                          await fav.toggleFavorite(movie);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(isFav
                                    ? '✅ Removed from favorites'
                                    : '❤️ Added to favorites'),
                              ),
                            );
                          }
                        },
                  icon: Icon(
                      isFav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 20),
                  label: Text(
                      isFav ? 'Remove from Favorites' : 'Add to Favorites'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isFav
                        ? AppTheme.error.withOpacity(0.12)
                        : AppTheme.accent,
                    foregroundColor:
                        isFav ? AppTheme.error : AppTheme.background,
                    side: isFav
                        ? const BorderSide(color: AppTheme.error)
                        : BorderSide.none,
                    elevation: 0,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 28),

          // Overview
          if (movie.overview.isNotEmpty) ...[
            _SectionTitle('Overview'),
            const SizedBox(height: 10),
            Text(movie.overview,
                style: const TextStyle(
                    color: AppTheme.textSecondary, height: 1.7, fontSize: 15)),
            const SizedBox(height: 28),
          ],

          // Details
          _SectionTitle('Details'),
          const SizedBox(height: 12),
          _DetailRow('Release Date', movie.releaseDate ?? 'Unknown'),
          _DetailRow('Rating', '${movie.ratingStr} / 10'),
          _DetailRow('Movie ID', '#${movie.id}'),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(color: AppTheme.accent, letterSpacing: 0.5));
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow(this.label, this.value);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        SizedBox(
          width: 120,
          child: Text(label,
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
        ),
        Expanded(
          child: Text(value,
              style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500)),
        ),
      ]),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _Chip({required this.icon, required this.label, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.background.withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 0.5),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: color, size: 13),
        const SizedBox(width: 5),
        Text(label,
            style: TextStyle(
                color: color, fontSize: 13, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}
