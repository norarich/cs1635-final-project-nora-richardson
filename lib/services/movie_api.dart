import 'dart:convert';
import 'package:http/http.dart' as http;

class MovieApi {
  static const String _baseUrl = 'https://api.themoviedb.org/3';

  static const String _token =
      String.fromEnvironment('TMDB_READ_ACCESS_TOKEN');

  Future<List<dynamic>> getPopularMovies() async {
    final url = Uri.parse('$_baseUrl/movie/popular');

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $_token',
        'accept': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load movies: ${response.statusCode}',
      );
    }

    final data = jsonDecode(response.body);

    return data['results'] as List<dynamic>;
  }
}
