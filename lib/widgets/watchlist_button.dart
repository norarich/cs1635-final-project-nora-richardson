import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/movie_model.dart';
import '../viewmodels/watchlist_view_model.dart';

class WatchlistButton extends StatelessWidget {
  final MovieModel movie;

  const WatchlistButton({
    super.key,
    required this.movie,
  });

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<WatchlistViewModel>();
    final isAdded = viewModel.isInWatchlist(movie.id);

    return OutlinedButton.icon(
      onPressed: () {
        viewModel.toggleWatchlist(movie);
      },
      icon: Icon(
        isAdded ? Icons.bookmark_added : Icons.bookmark_add_outlined,
        size: 18,
      ),
      label: Text(
        isAdded ? 'In Watchlist' : 'Add to Watchlist',
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: isAdded ? Colors.amber : Colors.white,
        side: BorderSide(
          color: isAdded ? Colors.amber : Colors.white54,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
