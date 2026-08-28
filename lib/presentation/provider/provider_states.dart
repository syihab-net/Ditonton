import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/domain/entities/movie_detail.dart';
import 'package:ditonton/domain/entities/tv_season.dart';
import 'package:ditonton/domain/entities/tv_series.dart';
import 'package:ditonton/domain/entities/tv_series_detail.dart';
import 'package:equatable/equatable.dart';

class MovieCollectionState extends Equatable {
  const MovieCollectionState({
    this.status = RequestState.empty,
    this.movies = const [],
    this.message = '',
  });

  final RequestState status;
  final List<Movie> movies;
  final String message;

  MovieCollectionState copyWith({
    RequestState? status,
    List<Movie>? movies,
    String? message,
  }) {
    return MovieCollectionState(
      status: status ?? this.status,
      movies: movies ?? this.movies,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, movies, message];
}

class MovieListState extends Equatable {
  const MovieListState({
    this.nowPlayingState = RequestState.empty,
    this.popularMoviesState = RequestState.empty,
    this.topRatedMoviesState = RequestState.empty,
    this.nowPlayingMovies = const [],
    this.popularMovies = const [],
    this.topRatedMovies = const [],
    this.message = '',
  });

  final RequestState nowPlayingState;
  final RequestState popularMoviesState;
  final RequestState topRatedMoviesState;
  final List<Movie> nowPlayingMovies;
  final List<Movie> popularMovies;
  final List<Movie> topRatedMovies;
  final String message;

  MovieListState copyWith({
    RequestState? nowPlayingState,
    RequestState? popularMoviesState,
    RequestState? topRatedMoviesState,
    List<Movie>? nowPlayingMovies,
    List<Movie>? popularMovies,
    List<Movie>? topRatedMovies,
    String? message,
  }) {
    return MovieListState(
      nowPlayingState: nowPlayingState ?? this.nowPlayingState,
      popularMoviesState: popularMoviesState ?? this.popularMoviesState,
      topRatedMoviesState: topRatedMoviesState ?? this.topRatedMoviesState,
      nowPlayingMovies: nowPlayingMovies ?? this.nowPlayingMovies,
      popularMovies: popularMovies ?? this.popularMovies,
      topRatedMovies: topRatedMovies ?? this.topRatedMovies,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [
    nowPlayingState,
    popularMoviesState,
    topRatedMoviesState,
    nowPlayingMovies,
    popularMovies,
    topRatedMovies,
    message,
  ];
}

class MovieDetailState extends Equatable {
  const MovieDetailState({
    this.movieState = RequestState.empty,
    this.recommendationState = RequestState.empty,
    this.movie,
    this.movieRecommendations = const [],
    this.message = '',
    this.isAddedToWatchlist = false,
    this.watchlistMessage = '',
  });

  final RequestState movieState;
  final RequestState recommendationState;
  final MovieDetail? movie;
  final List<Movie> movieRecommendations;
  final String message;
  final bool isAddedToWatchlist;
  final String watchlistMessage;

  MovieDetailState copyWith({
    RequestState? movieState,
    RequestState? recommendationState,
    MovieDetail? movie,
    List<Movie>? movieRecommendations,
    String? message,
    bool? isAddedToWatchlist,
    String? watchlistMessage,
  }) {
    return MovieDetailState(
      movieState: movieState ?? this.movieState,
      recommendationState: recommendationState ?? this.recommendationState,
      movie: movie ?? this.movie,
      movieRecommendations: movieRecommendations ?? this.movieRecommendations,
      message: message ?? this.message,
      isAddedToWatchlist: isAddedToWatchlist ?? this.isAddedToWatchlist,
      watchlistMessage: watchlistMessage ?? this.watchlistMessage,
    );
  }

  @override
  List<Object?> get props => [
    movieState,
    recommendationState,
    movie,
    movieRecommendations,
    message,
    isAddedToWatchlist,
    watchlistMessage,
  ];
}

class TVSeriesListState extends Equatable {
  const TVSeriesListState({
    this.onAirState = RequestState.empty,
    this.popularState = RequestState.empty,
    this.topRatedState = RequestState.empty,
    this.onAir = const [],
    this.popular = const [],
    this.topRated = const [],
    this.message = '',
  });

  final RequestState onAirState;
  final RequestState popularState;
  final RequestState topRatedState;
  final List<TVSeries> onAir;
  final List<TVSeries> popular;
  final List<TVSeries> topRated;
  final String message;

  TVSeriesListState copyWith({
    RequestState? onAirState,
    RequestState? popularState,
    RequestState? topRatedState,
    List<TVSeries>? onAir,
    List<TVSeries>? popular,
    List<TVSeries>? topRated,
    String? message,
  }) {
    return TVSeriesListState(
      onAirState: onAirState ?? this.onAirState,
      popularState: popularState ?? this.popularState,
      topRatedState: topRatedState ?? this.topRatedState,
      onAir: onAir ?? this.onAir,
      popular: popular ?? this.popular,
      topRated: topRated ?? this.topRated,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [
    onAirState,
    popularState,
    topRatedState,
    onAir,
    popular,
    topRated,
    message,
  ];
}

class TVSeriesDetailState extends Equatable {
  const TVSeriesDetailState({
    this.detailState = RequestState.empty,
    this.recommendationState = RequestState.empty,
    this.seasonState = RequestState.empty,
    this.tvSeries,
    this.selectedSeason,
    this.recommendations = const [],
    this.isAddedToWatchlist = false,
    this.message = '',
    this.watchlistMessage = '',
  });

  final RequestState detailState;
  final RequestState recommendationState;
  final RequestState seasonState;
  final TVSeriesDetail? tvSeries;
  final TVSeason? selectedSeason;
  final List<TVSeries> recommendations;
  final bool isAddedToWatchlist;
  final String message;
  final String watchlistMessage;

  TVSeriesDetailState copyWith({
    RequestState? detailState,
    RequestState? recommendationState,
    RequestState? seasonState,
    TVSeriesDetail? tvSeries,
    TVSeason? selectedSeason,
    List<TVSeries>? recommendations,
    bool? isAddedToWatchlist,
    String? message,
    String? watchlistMessage,
  }) {
    return TVSeriesDetailState(
      detailState: detailState ?? this.detailState,
      recommendationState: recommendationState ?? this.recommendationState,
      seasonState: seasonState ?? this.seasonState,
      tvSeries: tvSeries ?? this.tvSeries,
      selectedSeason: selectedSeason ?? this.selectedSeason,
      recommendations: recommendations ?? this.recommendations,
      isAddedToWatchlist: isAddedToWatchlist ?? this.isAddedToWatchlist,
      message: message ?? this.message,
      watchlistMessage: watchlistMessage ?? this.watchlistMessage,
    );
  }

  @override
  List<Object?> get props => [
    detailState,
    recommendationState,
    seasonState,
    tvSeries,
    selectedSeason,
    recommendations,
    isAddedToWatchlist,
    message,
    watchlistMessage,
  ];
}

class TVSeriesCollectionState extends Equatable {
  const TVSeriesCollectionState({
    this.status = RequestState.empty,
    this.items = const [],
    this.message = '',
  });

  final RequestState status;
  final List<TVSeries> items;
  final String message;

  TVSeriesCollectionState copyWith({
    RequestState? status,
    List<TVSeries>? items,
    String? message,
  }) {
    return TVSeriesCollectionState(
      status: status ?? this.status,
      items: items ?? this.items,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, items, message];
}
