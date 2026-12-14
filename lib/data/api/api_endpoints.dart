class ApiEndpoints {
  final upComingMovies = '/movie/upcoming';
  final popularMovies = '/movie/popular';
  final topRatedMovies = '/movie/top_rated';
  final nowPlayingMovies = '/movie/now_playing';
  final searchMovies = '/search/movie';

  String getRelatedShows(int movieId) => '/movie/$movieId/recommendations';
  final discoverMovies = '/discover/movie';

  // Posters: w500 is plenty for list/grid cards.
  final ImageBaseUrl = 'https://image.tmdb.org/t/p/w500';
  // Backdrops are wide, so use a bigger size.
  final BackdropBaseUrl = 'https://image.tmdb.org/t/p/w780';
}
