import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/models/movie.dart';
import '../../core/utils/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/movie_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../widgets/movie_card.dart';
import '../../widgets/shimmer_loader.dart';
import '../../widgets/search_field.dart';
import '../../widgets/state_views.dart';
import '../details/details_screen.dart';
import '../favorites/favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.user != null) {
        context.read<FavoritesProvider>().startListening(auth.user!.uid);
      }
      context.read<MovieProvider>().fetchTrending();
    });
  }

  void _goToDetails(Movie movie) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailsScreen(movie: movie)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          _MoviesTab(onMovieTap: _goToDetails),
          const FavoritesScreen(),
          _ProfileTab(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border:
              Border(top: BorderSide(color: AppTheme.cardBorder, width: 0.5)),
        ),
        child: BottomNavigationBar(
          currentIndex: _tab,
          onTap: (i) => setState(() => _tab = i),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.local_movies_outlined),
              activeIcon: Icon(Icons.local_movies_rounded),
              label: 'Movies',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_outline_rounded),
              activeIcon: Icon(Icons.favorite_rounded),
              label: 'Favorites',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _MoviesTab extends StatefulWidget {
  final ValueChanged<Movie> onMovieTap;
  const _MoviesTab({required this.onMovieTap});
  @override
  State<_MoviesTab> createState() => _MoviesTabState();
}

class _MoviesTabState extends State<_MoviesTab> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                          color: AppTheme.accent,
                          borderRadius: BorderRadius.circular(11)),
                      child: const Icon(Icons.movie_rounded,
                          color: AppTheme.background, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Text('Movie Explorer',
                        style: Theme.of(context).textTheme.titleLarge),
                  ]),
                  const SizedBox(height: 18),
                  SearchField(
                    onSearch: (q) => context.read<MovieProvider>().search(q),
                    onClear: () => context.read<MovieProvider>().clearSearch(),
                  ),
                  const SizedBox(height: 18),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Consumer<MovieProvider>(
              builder: (_, mp, __) {
                final label = mp.isSearching
                    ? 'Results for "${mp.query}"'
                    : 'Trending Today 🔥';
                final count = mp.isSearching
                    ? mp.searchResults.length
                    : mp.trending.length;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(label,
                          style: Theme.of(context).textTheme.titleMedium),
                      if (count > 0)
                        Text('$count movies',
                            style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                );
              },
            ),
          ),
          Consumer<MovieProvider>(
            builder: (_, mp, __) {
              final movies = mp.isSearching ? mp.searchResults : mp.trending;
              final state = mp.isSearching ? mp.searchState : mp.trendingState;
              final error = mp.isSearching ? mp.searchError : mp.trendingError;

              if (state == LoadState.loading && movies.isEmpty) {
                return SliverToBoxAdapter(child: MovieGridShimmer());
              }
              if (state == LoadState.error && movies.isEmpty) {
                return SliverToBoxAdapter(
                    child: ErrorView(
                        message: error ?? 'An error occurred',
                        onRetry: () => mp.isSearching
                            ? mp.search(mp.query)
                            : mp.fetchTrending(forceRefresh: true)));
              }
              if (movies.isEmpty) {
                return const SliverToBoxAdapter(
                    child: EmptyView(
                        title: 'No Results Found',
                        subtitle: 'Try a different search term'));
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.58,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => MovieCard(
                      movie: movies[i],
                      onTap: () => widget.onMovieTap(movies[i]),
                    ),
                    childCount: movies.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final fav = context.watch<FavoritesProvider>();
    final user = auth.user;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text('My Profile',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.cardBorder, width: 0.5),
              ),
              child: Row(children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: AppTheme.accent.withOpacity(0.2),
                  child: Text(
                    user?.initials ?? '?',
                    style: const TextStyle(
                        color: AppTheme.accent,
                        fontSize: 24,
                        fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.displayName ?? 'User',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(user?.email ?? '',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 20),
            _StatCard(
              icon: Icons.favorite_rounded,
              label: 'Favorites',
              value: '${fav.favorites.length} movies',
            ),
            const SizedBox(height: 12),
            _StatCard(
              icon: Icons.cloud_done_rounded,
              label: 'Storage',
              value: 'Firebase Firestore ☁️',
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () async {
                  context.read<FavoritesProvider>().stopListening();
                  await context.read<AuthProvider>().logout();
                },
                icon: const Icon(Icons.logout_rounded,
                    size: 18, color: AppTheme.error),
                label: const Text('Sign Out',
                    style: TextStyle(color: AppTheme.error)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.error),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _StatCard(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.cardBorder, width: 0.5),
      ),
      child: Row(children: [
        Icon(icon, color: AppTheme.accent, size: 20),
        const SizedBox(width: 14),
        Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyLarge)),
        Text(value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.accent, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}
