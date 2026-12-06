import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/movie_model.dart';
import '../viewmodels/movie_details_view_model.dart';
import '../widgets/watchlist_button.dart';

class MovieDetailsView extends StatelessWidget {
  final MovieModel movie;
  final String heroTag;


  const MovieDetailsView({
    super.key,
    required this.movie,
    required this.heroTag,
  });

   @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MovieDetailsViewModel>();

    // Use the movie from the previous screen immediately.
    // Replace it with the full details once they finish loading.
    final details = viewModel.movie ?? movie;

    return Scaffold(
      body: Stack(
        children: [
          _buildDetails(context, details),

          // Show a small loading indicator without hiding the movie.
          if (viewModel.isLoading && viewModel.movie == null)
            const Positioned(
              top: 12,
              right: 16,
              child: SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildError(
    BuildContext context,
    MovieDetailsViewModel viewModel,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 16),
            Text(viewModel.errorMessage!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: viewModel.loadDetails,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetails(
    BuildContext context,
    MovieModel movie,
  ) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 260,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: movie.backdropUrl != null
                ? Image.network(
                    movie.backdropUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        _backdropPlaceholder(),
                  )
                : _backdropPlaceholder(),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [   
                LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale =
                        MediaQuery.textScalerOf(context).scale(1.0);

                    // Stack the poster and information on narrow screens
                    // or when the user has enlarged their text.
                    final useVerticalLayout =
                        constraints.maxWidth < 500 || textScale > 1.3;

                    final poster = Hero(
                      tag: heroTag,
                      transitionOnUserGestures: true,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 200,
                          height: 300,
                          child: movie.posterUrl != null
                              ? Image.network(
                                  movie.posterUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => _posterPlaceholder(),
                                )
                              : _posterPlaceholder(),
                        ),
                      ),
                    );

                    final movieInfo = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          movie.title,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          movie.releaseYear,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber),
                            const SizedBox(width: 6),
                            Text(
                              movie.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const Text(' / 10'),
                          ],
                        ),
                        if (movie.runtime != null) ...[
                          const SizedBox(height: 8),
                          Text('${movie.runtime} minutes'),
                        ],
                        const SizedBox(height: 16),
                        WatchlistButton(movie: movie),
                      ],
                    );

                    if (useVerticalLayout) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(child: poster),
                          const SizedBox(height: 24),
                          movieInfo,
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        poster,
                        const SizedBox(width: 18),
                        Expanded(child: movieInfo),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 28),

                if (movie.genres.isNotEmpty) ...[
                  const Text(
                    'Genres',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: movie.genres.map((genre) {
                      return Chip(label: Text(genre));
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                ],

                const Text(
                  'Overview',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  movie.overview.isEmpty
                      ? 'No overview is available for this movie.'
                      : movie.overview,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 28),
                if (movie.releaseDate != null &&
                    movie.releaseDate!.isNotEmpty) ...[
                  const Text(
                    'Release Date',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(movie.releaseDate!),
                ],
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _backdropPlaceholder() {
    return Container(
      color: Colors.black26,
      child: const Center(
        child: Icon(Icons.movie, size: 64),
      ),
    );
  }

  Widget _posterPlaceholder() {
    return Container(
      color: Colors.black26,
      child: const Center(
        child: Icon(Icons.movie, size: 40),
      ),
    );
  }
}
