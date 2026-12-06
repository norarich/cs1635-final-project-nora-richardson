import 'package:flutter/material.dart';

import '../models/movie_model.dart';

class MovieCard extends StatelessWidget {
  final MovieModel movie;
  final VoidCallback? onTap;
  final String heroTag;

  const MovieCard({
    super.key,
    required this.movie,
    required this.heroTag,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale =
            MediaQuery.textScalerOf(context).scale(1.0);

        // Only use a horizontal layout on wide screens
        // when the user has not enlarged their text.
        final useHorizontalLayout =
            constraints.maxWidth > 500 && textScale <= 1.3;

        // Keep posters a consistent size on phone screens.
        final posterWidth = useHorizontalLayout
            ? 120.0
            : constraints.maxWidth.clamp(0.0, 180.0);

        final posterHeight = posterWidth * 1.45;

        final poster = Hero(
          tag: heroTag,
          flightShuttleBuilder: (
            flightContext,
            animation,
            flightDirection,
            fromHeroContext,
            toHeroContext,
          ) {
            return Material(
              color: Colors.transparent,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: movie.posterUrl == null
                    ? const ColoredBox(
                        color: Colors.black26,
                        child: Icon(Icons.movie, size: 40),
                      )
                    : Image.network(
                        movie.posterUrl!,
                        fit: BoxFit.cover,
                      ),
              ),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: posterWidth,
              height: posterHeight,
              child: movie.posterUrl == null
                  ? const ColoredBox(
                      color: Colors.black26,
                      child: Center(
                        child: Icon(Icons.movie, size: 40),
                      ),
                    )
                  : Image.network(
                      movie.posterUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const ColoredBox(
                          color: Colors.black26,
                          child: Center(
                            child: Icon(Icons.movie, size: 40),
                          ),
                        );
                      },
                    ),
            ),
          ),
        );

        final movieInfo = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              movie.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star,
                      color: Colors.amber,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(movie.rating.toStringAsFixed(1)),
                  ],
                ),
                Text(
                  movie.releaseYear,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        );

        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: double.infinity,
            child: useHorizontalLayout
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      poster,
                      const SizedBox(width: 12),
                      Expanded(child: movieInfo),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(child: poster),
                      const SizedBox(height: 10),
                      movieInfo,
                    ],
                  ),
          ),
        );
      },
    );
  }
}
