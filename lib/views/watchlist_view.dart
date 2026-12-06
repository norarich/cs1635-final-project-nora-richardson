import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/movie_model.dart';
import '../repositories/movie_repository.dart';
import '../viewmodels/movie_details_view_model.dart';
import '../viewmodels/watchlist_view_model.dart';
import '../widgets/movie_card.dart';
import '../views/movie_details_view.dart';

class WatchlistView extends StatelessWidget {
  const WatchlistView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<WatchlistViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Watchlist',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _buildContent(context, viewModel),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WatchlistViewModel viewModel,
  ) {
    if (viewModel.movies.isEmpty) {
      return _buildEmptyState(context);
    }

    final textScale = MediaQuery.textScalerOf(context).scale(1.0);

    final crossAxisCount = textScale > 1.3 ? 1 : 2;

    final mainAxisExtent = crossAxisCount == 1
        ? 360.0 + ((textScale - 1.3) * 80)
        : null;

    final cardAspectRatio = 0.50 / textScale;

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      physics: const AlwaysScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 12,
        mainAxisSpacing: textScale > 1.3 ? 12 : 20,
        mainAxisExtent: mainAxisExtent,
        childAspectRatio: cardAspectRatio,
      ),
      itemCount: viewModel.movies.length,
      itemBuilder: (context, index) {
        final movie = viewModel.movies[index];
        final heroTag = 'watchlist-${movie.id}';

        return Center(
          child: MovieCard(
            movie: movie,
            heroTag: heroTag,
            onTap: () => _openMovieDetails(
              context,
              movie,
              heroTag,
            ),
          ),
        );
      },
    );
  }

  
  Widget _buildEmptyState(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: (
            MediaQuery.sizeOf(context).height -
            MediaQuery.paddingOf(context).vertical -
            kToolbarHeight
          ).clamp(0.0, double.infinity),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.bookmark_border,
                size: 80,
                color: Colors.grey,
              ),
              const SizedBox(height: 20),
              Text(
                'Nothing on your watchlist yet',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                "Found something interesting? Add it to your "
                "watchlist and it'll be waiting here.",
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.grey,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.movie),
                label: const Text('Discover Movies'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openMovieDetails(
    BuildContext context,
    MovieModel movie,
    String heroTag,
  ) {
    final repository = context.read<MovieRepository>();

    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 700),
        reverseTransitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (context, animation, secondaryAnimation) {
          return ChangeNotifierProvider(
            create: (_) => MovieDetailsViewModel(
              repository,
              movie.id,
            )..loadDetails(),
            child: MovieDetailsView(
              movie: movie,
              heroTag: heroTag,
            ),
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
      ),
    );
  }
}
