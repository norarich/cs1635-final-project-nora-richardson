import 'package:flutter/foundation.dart';

import '../models/movie_model.dart';
import '../repositories/movie_repository.dart';

class DiscoverViewModel extends ChangeNotifier {
  final MovieRepository _repository;

  DiscoverViewModel(this._repository);

  List<MovieModel> _trendingMovies = [];
  List<MovieModel> _popularMovies = [];
  List<MovieModel> _topRatedMovies = [];
  List<MovieModel> _searchResults = [];

  bool _isLoading = false;
  bool _isSearching = false;
  String? _errorMessage;

  List<MovieModel> get trendingMovies =>
      List.unmodifiable(_trendingMovies);

  List<MovieModel> get popularMovies =>
      List.unmodifiable(_popularMovies);

  List<MovieModel> get topRatedMovies =>
      List.unmodifiable(_topRatedMovies);

  List<MovieModel> get searchResults =>
      List.unmodifiable(_searchResults);

  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  String? get errorMessage => _errorMessage;

  Future<void> loadMovies() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getTrendingMovies(),
        _repository.getPopularMovies(),
        _repository.getTopRatedMovies(),
      ]);

      _trendingMovies = results[0];
      _popularMovies = results[1];
      _topRatedMovies = results[2];
    } catch (error) {
      _errorMessage = 'Unable to load movies. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      _errorMessage = null;
      notifyListeners();
      return;
    }

    _isSearching = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _searchResults = await _repository.searchMovies(query.trim());
    } catch (error) {
      _errorMessage = 'Unable to search movies. Please try again.';
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchResults = [];
    _errorMessage = null;
    notifyListeners();
  }
}
