import 'package:flutter_test/flutter_test.dart';
import 'package:mpx/models/movie_model.dart';
import 'package:mpx/viewmodels/watchlist_view_model.dart';

void main() {
  group('watchlist view model tests', () {
    late WatchlistViewModel viewModel;

    const movie = MovieModel(
      id: 1,
      title: 'Inception',
      overview: 'A thief enters peoples dreams.',
      rating: 8.8,
    );

    setUp(() {
      viewModel = WatchlistViewModel();
    });

    test('watchlist inital state is empty', () {
      expect(viewModel.movies, isEmpty);
      expect(viewModel.isInWatchlist(movie.id), isFalse);
    });

    test('adding a movie is reflected in watchlist', () {
      viewModel.toggleWatchlist(movie);

      expect(viewModel.movies, contains(movie));
      expect(viewModel.movies.length, 1);
      expect(viewModel.isInWatchlist(movie.id), isTrue);
    });

    test('removing a movie is reflected watchlist', () {
      viewModel.toggleWatchlist(movie);
      viewModel.toggleWatchlist(movie);

      expect(viewModel.movies, isEmpty);
      expect(viewModel.isInWatchlist(movie.id), isFalse);
    });
  });
}