import 'package:cinestream/data/api/api_client.dart';
import 'package:cinestream/data/api/api_endpoints.dart';
import 'package:cinestream/data/models/movie_model.dart';

class MoviesServices {
  final ApiClient _client = ApiClient();
  final ApiEndpoints _endpoints = ApiEndpoints();

  Future<List<Movie>> _fetch(
    String path, {
    Map<String, dynamic>? query,
    bool Function(Movie)? where,
  }) async {
    try {
      final response = await _client.getData(
        path,
        query: {'language': 'en-US', 'page': 1, ...?query},
      );
      if (response.statusCode == 200 && response.data is Map) {
        final results = (response.data['results'] as List?) ?? [];
        // Skip movies with missing data instead of failing the whole list.
        final movies = <Movie>[];
        for (final item in results) {
          try {
            movies.add(Movie.fromJson(Map<String, dynamic>.from(item)));
          } catch (_) {}
        }
        return where == null ? movies : movies.where(where).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<List<Movie>> getupComingMovies() => _fetch(_endpoints.upComingMovies);

  Future<List<Movie>> getTopRatedMovies() => _fetch(_endpoints.topRatedMovies);

  Future<List<Movie>> getPopularMovies() => _fetch(_endpoints.popularMovies);

  Future<List<Movie>> getNowPlayingMovies() =>
      _fetch(_endpoints.nowPlayingMovies);

  Future<List<Movie>> getRelatedMovies(Movie movie) =>
      _fetch(_endpoints.getRelatedShows(movie.id));

  Future<List<Movie>> searchMovies(String query) {
    final text = query.trim();
    if (text.isEmpty) return Future.value([]);
    return _fetch(_endpoints.searchMovies, query: {'query': text});
  }

  Future<List<Movie>> getMoviesByGenre(int genreId) =>
      _fetch(_endpoints.discoverMovies, query: {'with_genres': genreId});
}
