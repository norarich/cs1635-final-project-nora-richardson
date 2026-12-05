import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/movie_model.dart';

abstract class MovieApiService {
  Future<List<MovieModel>> fetchPopularMovies();

  Future<List<MovieModel>> fetchTrendingMovies();

  Future<List<MovieModel>> fetchTopRatedMovies();

  Future<List<MovieModel>> searchMovies(String query);

  Future<MovieModel> fetchMovieDetails(int movieId);
}

class TmdbMovieApiService implements MovieApiService {
  static const String _baseUrl = 'https://api.themoviedb.org/3';

  static const String _token = 'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiIzNGE3NzgxYjA4ZmM4ODE4MzYyYjYzZWU2YzU0ZTM2YiIsIm5iZiI6MTc5NjQxMTE5My43OTUsInN1YiI6IjZiMTMwZjM5YjNjYTM0ZWUyZDRkM2Q5YyIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.I3owhYdva7_IJSTMLCe1z8kqGLCwYUqeku2j3ILggOs';


  final http.Client _client;

  TmdbMovieApiService({http.Client? client})
      : _client = client ?? http.Client();

  Future<Map<String, dynamic>> _get(String endpoint) async {
    if (_token.isEmpty) {
      throw Exception('TMDB API token is missing.');
    }

    final response = await _client.get(
      Uri.parse('$_baseUrl$endpoint'),
      headers: {
        'Authorization': 'Bearer $_token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception(
        'TMDB request failed: ${response.statusCode}',
      );
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<MovieModel>> _fetchMovieList(String endpoint) async {
    final data = await _get(endpoint);
    final results = data['results'] as List<dynamic>;

    return results
        .map(
          (movie) => MovieModel.fromJson(
            movie as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  @override
  Future<List<MovieModel>> fetchPopularMovies() {
    return _fetchMovieList('/movie/popular');
  }

  @override
  Future<List<MovieModel>> fetchTrendingMovies() {
    return _fetchMovieList('/trending/movie/week');
  }

  @override
  Future<List<MovieModel>> fetchTopRatedMovies() {
    return _fetchMovieList('/movie/top_rated');
  }

  @override
  Future<List<MovieModel>> searchMovies(String query) {
    final encodedQuery = Uri.encodeQueryComponent(query);

    return _fetchMovieList('/search/movie?query=$encodedQuery');
  }

  @override
  Future<MovieModel> fetchMovieDetails(int movieId) async {
    final data = await _get('/movie/$movieId');
    return MovieModel.fromJson(data);
  }

  void dispose() {
    _client.close();
  }
}
