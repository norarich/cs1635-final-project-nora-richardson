import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/movie_model.dart';

// Runs in a background isolate when supported.
List<MovieModel> _parseMovieList(String responseBody) {
  final data = jsonDecode(responseBody) as Map<String, dynamic>;
  final results = data['results'] as List<dynamic>;

  return results
      .map(
        (movie) => MovieModel.fromJson(
          movie as Map<String, dynamic>,
        ),
      )
      .toList();
}

// Runs in a background isolate when supported.
MovieModel _parseMovieDetails(String responseBody) {
  final data = jsonDecode(responseBody) as Map<String, dynamic>;
  return MovieModel.fromJson(data);
}

abstract class MovieApiService {
  Future<List<MovieModel>> fetchPopularMovies();

  Future<List<MovieModel>> fetchTrendingMovies();

  Future<List<MovieModel>> fetchTopRatedMovies();

  Future<List<MovieModel>> searchMovies(String query);

  Future<MovieModel> fetchMovieDetails(int movieId);
}

class TmdbMovieApiService implements MovieApiService {
  static const String _baseUrl = 'https://api.themoviedb.org/3';

  static const String _token =
      String.fromEnvironment('TMDB_READ_ACCESS_TOKEN');

  final http.Client _client;

  TmdbMovieApiService({http.Client? client})
      : _client = client ?? http.Client();

  Future<String> _get(String endpoint) async {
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

    return response.body;
  }

  Future<List<MovieModel>> _fetchMovieList(String endpoint) async {
    final responseBody = await _get(endpoint);

    return compute(_parseMovieList, responseBody);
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
    final responseBody = await _get('/movie/$movieId');

    return compute(_parseMovieDetails, responseBody);
  }

  void dispose() {
    _client.close();
  }
}
