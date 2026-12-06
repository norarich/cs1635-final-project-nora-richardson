import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'repositories/movie_repository.dart';
import 'services/movie_api_service.dart';
import 'viewmodels/discover_view_model.dart';
import 'views/home_view.dart';
import 'viewmodels/watchlist_view_model.dart';

void main() {
  final apiService = TmdbMovieApiService();
  final movieRepository = MovieRepository(apiService);

  runApp(
    MultiProvider(
      providers: [
        Provider<MovieRepository>.value(
          value: movieRepository,
        ),
        ChangeNotifierProvider(
          create: (_) => DiscoverViewModel(movieRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => WatchlistViewModel(),
        ),
      ],
      child: const CritickApp(),
    ),
  );
}


class CritickApp extends StatelessWidget {
  const CritickApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Critick',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF101014),
      ),
      home: const HomeView(),
    );
  }
}
