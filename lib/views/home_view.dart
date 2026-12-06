import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/discover_view_model.dart';
import '../widgets/movie_card.dart';
import '../models/movie_model.dart';
import '../repositories/movie_repository.dart';
import '../viewmodels/movie_details_view_model.dart';
import 'movie_details_view.dart';
import 'watchlist_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final TextEditingController _searchController =
      TextEditingController();
  final PageController _pageController = PageController();
  int _selectedCategory = 0;

  final List<String> _categories = [
    'Trending',
    'Popular',
    'Top Rated',
  ];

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
    _pageController.dispose();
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

  void _changeCategory(int index) {
    setState(() {
      _selectedCategory = index;
    });

    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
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
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const WatchlistView(),
                ),
              );
            },
            icon: const Icon(Icons.bookmark_outline),
            label: const Text('Watchlist'),
          )
        ],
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

    return Column(
      children: [
        _buildCategoryTabs(),

        Expanded(
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _selectedCategory = index;
              });
            },
            children: [
              _buildCategoryPage(
                'Trending',
                viewModel.trendingMovies,
              ),
              _buildCategoryPage(
                'Popular',
                viewModel.popularMovies,
              ),
              _buildCategoryPage(
                'Top Rated',
                viewModel.topRatedMovies,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: List.generate(_categories.length, (index) {
          final isSelected = _selectedCategory == index;

          return Expanded(
            child: InkWell(
              onTap: () => _changeCategory(index),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  children: [
                    Text(
                      _categories[index],
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 3,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
  
  Widget _buildCategoryPage(
  String title,
  List<MovieModel> movies,
  ) {
    return RefreshIndicator(
      onRefresh: context.read<DiscoverViewModel>().loadMovies,
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: movies.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 20,
          childAspectRatio: 0.48,
        ),
        itemBuilder: (context, index) {
          final movie = movies[index];
          final heroTag = '$title-${movie.id}-$index';

          return Center(
            child: MovieCard(
              movie: movie,
              heroTag: heroTag,
              onTap: () => _openMovieDetails(movie, heroTag),
            ),
          );
        },
      ),
    );
  }
}
