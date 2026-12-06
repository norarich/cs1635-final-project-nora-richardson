
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mpx/models/movie_model.dart';
import 'package:mpx/repositories/movie_repository.dart';
import 'package:mpx/viewmodels/discover_view_model.dart';
import 'package:mpx/views/home_view.dart';

class FakeMovieRepository implements MovieRepository {
  List<MovieModel> trendingMovies = [];
  List<MovieModel> popularMovies = [];
  List<MovieModel> topRatedMovies = [];
  List<MovieModel> searchResults = [];

  Completer<List<MovieModel>>? loadCompleter;
  bool shouldFailLoad = false;

  Future<List<MovieModel>> _load(List<MovieModel> movies) async {
    if (loadCompleter != null) {
      return loadCompleter!.future;
    }

    if (shouldFailLoad) {
      throw Exception('Failed to load movies');
    }

    return movies;
  }

  @override
  Future<List<MovieModel>> getTrendingMovies() {
    return _load(trendingMovies);
  }

  @override
  Future<List<MovieModel>> getPopularMovies() {
    return _load(popularMovies);
  }

  @override
  Future<List<MovieModel>> getTopRatedMovies() {
    return _load(topRatedMovies);
  }

  @override
  Future<List<MovieModel>> searchMovies(String query) async {
    return searchResults;
  }

  @override
  Future<MovieModel> getMovieDetails(int movieId) async {
    return trendingMovies.firstWhere((movie) => movie.id == movieId);
  }
}

MovieModel createMovie(int id, String title) {
  return MovieModel(
    id: id,
    title: title,
    overview: 'Test movie overview',
    rating: 8.0,
    releaseDate: '2025-01-01',
  );
}

Widget createTestApp(
  FakeMovieRepository repository, {
  TextScaler textScaler = TextScaler.noScaling,
}) {
  return MultiProvider(
    providers: [
      Provider<MovieRepository>.value(value: repository),
      ChangeNotifierProvider(
        create: (_) => DiscoverViewModel(repository),
      ),
    ],
    child: MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: textScaler),
        child: const HomeView(),
      ),
    ),
  );
}

void main() {
  group('discovery page tests', () {
    late FakeMovieRepository repository;

    setUp(() {
      repository = FakeMovieRepository();

      repository.trendingMovies = [
        createMovie(1, 'Trending Movie'),
      ];

      repository.popularMovies = [
        createMovie(2, 'Popular Movie'),
      ];

      repository.topRatedMovies = [
        createMovie(3, 'Top Rated Movie'),
      ];
    });

    testWidgets('displays the Critick title and Watchlist button',
        (tester) async {
      await tester.pumpWidget(createTestApp(repository));
      await tester.pumpAndSettle();

      expect(find.text('Critick'), findsOneWidget);
      expect(find.text('Watchlist'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('displays all three movie categories',
        (tester) async {
      await tester.pumpWidget(createTestApp(repository));
      await tester.pumpAndSettle();

      expect(find.text('Trending'), findsOneWidget);
      expect(find.text('Popular'), findsOneWidget);
      expect(find.text('Top Rated'), findsOneWidget);
    });

    testWidgets('displays an error message when movies fail to load',
        (tester) async {
      repository.shouldFailLoad = true;

      await tester.pumpWidget(createTestApp(repository));
      await tester.pumpAndSettle();

      expect(
        find.text('Unable to load movies. Please try again.'),
        findsOneWidget,
      );

      expect(find.text('Try Again'), findsOneWidget);
    });
  });
}
