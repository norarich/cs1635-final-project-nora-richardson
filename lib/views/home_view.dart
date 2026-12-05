import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/discover_view_model.dart';
import '../widgets/movie_card.dart';
import '../models/movie_model.dart';
import '../repositories/movie_repository.dart';
import '../viewmodels/movie_details_view_model.dart';
import 'movie_details_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final TextEditingController _searchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<DiscoverViewModel>().loadMovies();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openMovieDetails(MovieModel movie, String heroTag) {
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

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<DiscoverViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Critick',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (query) {
                  viewModel.search(query);
                },
                decoration: InputDecoration(
                  hintText: 'Search movies...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      viewModel.clearSearch();
                    },
                  ),
                ),
              ),
            ),
            Expanded(
              child: _buildContent(viewModel),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(DiscoverViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (viewModel.errorMessage != null &&
        viewModel.trendingMovies.isEmpty &&
        viewModel.popularMovies.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(viewModel.errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: viewModel.loadMovies,
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    if (_searchController.text.trim().isNotEmpty) {
      if (viewModel.isSearching) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      if (viewModel.searchResults.isEmpty) {
        return const Center(
          child: Text('No movies found.'),
        );
      }

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Search Results',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 16,
            children: viewModel.searchResults
              .asMap()
              .entries
              .map((entry) {
            final index = entry.key;
            final movie = entry.value;
            final heroTag = 'search-${movie.id}-$index';

            return MovieCard(
              movie: movie,
              heroTag: heroTag,
              onTap: () => _openMovieDetails(movie, heroTag),
            );
          }).toList(),
          ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: viewModel.loadMovies,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _buildMovieSection(
            'Trending This Week',
            viewModel.trendingMovies,
          ),
          _buildMovieSection(
            'Popular Movies',
            viewModel.popularMovies,
          ),
          _buildMovieSection(
            'Top Rated',
            viewModel.topRatedMovies,
          ),
        ],
      ),
    );
  }

  Widget _buildMovieSection(
    String title,
    List<MovieModel> movies,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 250,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: movies.length,
              itemBuilder: (context, index) {
                final movie = movies[index];
                final heroTag = '$title-${movie.id}-$index';

                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: MovieCard(
                    movie: movie,
                    heroTag: heroTag,
                    onTap: () => _openMovieDetails(movie, heroTag),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
