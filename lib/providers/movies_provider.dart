import 'package:cinestream/data/models/genere_model.dart';
import 'package:cinestream/data/models/movie_model.dart';
import 'package:cinestream/data/services/movies_services.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class MoviesProvider with ChangeNotifier {
  final MoviesServices _movieServices = MoviesServices();
  List<Movie> _upComingMovies = [];
  List<Movie> _topRatedMovies = [];
  List<Movie> _popularMovies = [];
  List<Movie> _nowPlayingMovies = [];
  Movie? _randomMovie;
  set randomMovie(Movie? value) {
    _randomMovie = value;
    notifyListeners();
  }

  bool _isLoading = true;
  bool _hasError = false;

  List<Movie> get upComingMovies => _upComingMovies;
  List<Movie> get topRatedMovies => _topRatedMovies;
  List<Movie> get popularMovies => _popularMovies;
  List<Movie> get nowPlayingMovies => _nowPlayingMovies;
  Movie? get randomMovie => _randomMovie;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  MoviesProvider() {
    loadMovies();
  }
  Future<void> loadMovies() async {
    _isLoading = true;
    _hasError = false;
    notifyListeners();

    // Fetch the 4 lists in parallel instead of one after another.
    final results = await Future.wait([
      _movieServices.getupComingMovies(),
      _movieServices.getTopRatedMovies(),
      _movieServices.getPopularMovies(),
      _movieServices.getNowPlayingMovies(),
    ]);
    _upComingMovies = results[0];
    _topRatedMovies = results[1];
    _popularMovies = results[2];
    _nowPlayingMovies = results[3];

    // Every list empty => network/API problem, let the UI show a retry.
    _hasError = results.every((list) => list.isEmpty);

    if (_topRatedMovies.isNotEmpty) {
      // Shuffle a copy so the real top-rated order is kept.
      _randomMovie = (List<Movie>.of(_topRatedMovies)..shuffle()).first;
    } else {
      _randomMovie = null;
    }
    _isLoading = false;
    notifyListeners();
  }

  String getFirstGenre({
    required Movie currentMovie,
    required int index,
    required List<Movie> moviesList,
  }) {
    if (currentMovie.genreIds.isEmpty) {
      return "N/A";
    }
    String foundGenre = genresList
        .toList()
        .firstWhere(
          (element) => element.id == moviesList[index].genreIds[0],
          orElse: () =>
              Genre(id: 0, name: "N/A", colors: [], icon: Icons.error),
        )
        .name;
    return foundGenre;
  }
}

