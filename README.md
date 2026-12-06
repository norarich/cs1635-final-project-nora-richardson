# Critick

Critick is a movie discovery app much like Letterboxd! It allows users to easily discover trending, popular, and top-rated movies within one cohesive interface and add movies to a watchlist. Users can click on movies to see their ratings, genres, synopses, and other relevant information. Additionally, users can easily search for any movie and add those movies to their watchlist as well!

## Screenshots

<p align="center">
  <img src="image.png" width="600" alt="Discovery Page"/>
  <br/>
  <em>Discovery Page</em>
</p>

<p align="center">
  <img src="image-1.png" width="600" alt="Empty Watchlist"/>
  <br/>
  <em>Empty Watchlist</em>
</p>

<p align="center">
  <img src="image-2.png" width="600" alt="Search Results"/>
  <br/>
  <em>Search Results</em>
</p>

<p align="center">
  <img src="image-3.png" width="600" alt="Details Page"/>
  <br/>
  <em>Details Page</em>
</p>

<p align="center">
  <img src="Simulator Screen Recording - iPhone 17 - 2026-12-06 at 15.29.32.gif" width="600" alt="Details Page"/>
  <br/>
  <em>Animation and Gesture</em>
</p>


### The Movie Database (TMDB) API

Critick uses the TMDB API to retrieve movie information.

This application uses the following TMDB endpoints:
- Trending Movies: Retrieves currently trending movies.
- Popular Movies: Retrieves popular movies.
- Top Rated Movies: Retrieves movies with high user ratings.
- Movie Search: Allows users to search for movies by title.
- Movie Details: Retrieves additional information about an individual movie, including overviews, genres, runtime, and ratings.

API requests are handled through a dedicated `TmdbMovieApiService`, which communicates with the TMDB API using HTTP requests. The API access token is supplied through a Dart environment variable and is not hardcoded into the application.


## MVVM Architecture Diagram

```text
                  CRITICK APPLICATION
                           |
          +----------------+----------------+
          |                                 |
          v                                 v
    VIEWS (UI)                         VIEWMODELS
          |                                 |
    +-----+----------+             +--------+----------+
    |     |          |             |        |          |
    v     v          v             v        v          v
  Home  Movie     Watchlist     Discover  Movie     Watchlist
  View  Details     View        ViewModel Details   ViewModel
         View                            ViewModel
          |                                 |
          +---------- Provider -------------+
                           |
                           v
                    DATA LAYER
                           |
                    MovieRepository
                           |
                           v
                    MovieApiService
                           |
                           v
                  TmdbMovieApiService
                           |
                 +---------+---------+
                 |                   |
                 v                   v
             TMDB REST API      compute()
                                  Background
                                   Isolate
                                      |
                                      v
                                  JSON Parsing
                                      |
                                      v
                                   MovieModel
                                      |
                                      v
                                ViewModels
                                      |
                                      v
                                  Views (UI)

              MODELS
                 |
             MovieModel
                 |
        Represents movie data
        retrieved from TMDB
```

### Running the Application

1. Clone the repository:

   ```bash
   git clone <repository-url>
   ```

2. Navigate to the project directory:

   ```bash
   cd cs1635-final-project-nora-richardson
   ```

3. Install the project dependencies:

   ```bash
   flutter pub get
   ```

4. Run the application with your TMDB API Read Access Token:

   ```bash
   flutter run --dart-define=TMDB_READ_ACCESS_TOKEN=YOUR_ACCESS_TOKEN
   ```

5. To run the automated tests:

   ```bash
   flutter test
   ```
