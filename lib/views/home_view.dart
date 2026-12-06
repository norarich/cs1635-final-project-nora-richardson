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
          Builder(
            builder: (context) {
              final textScale =
                  MediaQuery.textScalerOf(context).scale(1.0);

              if (textScale > 1.3) {
                return IconButton(
                  tooltip: 'My Watchlist',
                  icon: const Icon(Icons.bookmark_outline),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const WatchlistView(),
                      ),
                    );
                  },
                );
              }

              return TextButton.icon(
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
              );
            },
          ),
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
      return LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 56,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      viewModel.errorMessage!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: viewModel.loadMovies,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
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
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(_categories.length, (index) {
            final isSelected = _selectedCategory == index;

            return Padding(
              padding: const EdgeInsets.only(right: 24),
              child: InkWell(
                onTap: () => _changeCategory(index),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 4,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _categories[index],
                        maxLines: 1,
                        softWrap: false,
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
                        width: 48,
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
      ),
    );
  }


  
  
  Widget _buildCategoryPage(
    String title,
    List<MovieModel> movies,
  ) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);

    final crossAxisCount = textScale > 1.3 ? 1 : 2;

    // Use a fixed height for large-text cards to avoid excess whitespace.
    final mainAxisExtent = crossAxisCount == 1
        ? 360.0 + ((textScale - 1.3) * 80)
        : null;

    final cardAspectRatio = 0.52 / textScale;

    return RefreshIndicator(
      onRefresh: context.read<DiscoverViewModel>().loadMovies,
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: movies.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 12,
          mainAxisSpacing: textScale > 1.3 ? 12 : 20,
          mainAxisExtent: mainAxisExtent,
          childAspectRatio: cardAspectRatio,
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
