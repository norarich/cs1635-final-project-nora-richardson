import '../models/movie_model.dart';
import '../services/movie_api_service.dart';

class MovieRepository {
  final MovieApiService _apiService;

  MovieRepository(this._apiService);

  Future<List<MovieModel>> getPopularMovies() {
    return _apiService.fetchPopularMovies();
  }

  Future<List<MovieModel>> getTrendingMovies() {
    return _apiService.fetchTrendingMovies();
  }

  Future<List<MovieModel>> getTopRatedMovies() {
    return _apiService.fetchTopRatedMovies();
  }

  Future<List<MovieModel>> searchMovies(String query) {
    return _apiService.searchMovies(query);
  }

  Future<MovieModel> getMovieDetails(int movieId) {
    return _apiService.fetchMovieDetails(movieId);
  }
}
