import 'package:flutter/material.dart';
import '../models/movie_model.dart';

class WatchlistViewModel extends ChangeNotifier {
  final List<MovieModel> _movies = [];

  List<MovieModel> get movies => List.unmodifiable(_movies);

  bool isInWatchlist(int movieId) {
    return _movies.any((movie) => movie.id == movieId);
  }

  void toggleWatchlist(MovieModel movie) {
    if (isInWatchlist(movie.id)) {
      _movies.removeWhere((item) => item.id == movie.id);
    } else {
      _movies.add(movie);
    }

    notifyListeners();
  }
}
