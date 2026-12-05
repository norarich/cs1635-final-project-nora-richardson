import 'package:flutter/foundation.dart';

import '../models/movie_model.dart';
import '../repositories/movie_repository.dart';

class MovieDetailsViewModel extends ChangeNotifier {
  final MovieRepository _repository;
  final int movieId;

  MovieModel? _movie;
  bool _isLoading = false;
  String? _errorMessage;

  MovieDetailsViewModel(this._repository, this.movieId);

  MovieModel? get movie => _movie;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadDetails() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _movie = await _repository.getMovieDetails(movieId);
    } catch (error) {
      _errorMessage = 'Unable to load movie details.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
