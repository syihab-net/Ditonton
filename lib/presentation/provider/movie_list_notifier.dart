import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/domain/usecases/get_now_playing_movies.dart';
import 'package:ditonton/domain/usecases/get_popular_movies.dart';
import 'package:ditonton/domain/usecases/get_top_rated_movies.dart';
import 'package:ditonton/presentation/provider/provider_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MovieListNotifier extends Cubit<MovieListState> {
  MovieListNotifier({
    required this.getNowPlayingMovies,
    required this.getPopularMovies,
    required this.getTopRatedMovies,
  }) : super(const MovieListState());

  final GetNowPlayingMovies getNowPlayingMovies;
  final GetPopularMovies getPopularMovies;
  final GetTopRatedMovies getTopRatedMovies;
  RequestState get nowPlayingState => state.nowPlayingState;
  RequestState get popularMoviesState => state.popularMoviesState;
  RequestState get topRatedMoviesState => state.topRatedMoviesState;
  List<Movie> get nowPlayingMovies => state.nowPlayingMovies;
  List<Movie> get popularMovies => state.popularMovies;
  List<Movie> get topRatedMovies => state.topRatedMovies;
  String get message => state.message;

  Future<void> fetchNowPlayingMovies() async {
    emit(state.copyWith(nowPlayingState: RequestState.loading, message: ''));
    final result = await getNowPlayingMovies.execute();
    result.fold(
      (failure) => emit(
        state.copyWith(
          nowPlayingState: RequestState.error,
          message: failure.message,
        ),
      ),
      (movies) => emit(
        state.copyWith(
          nowPlayingState: RequestState.loaded,
          nowPlayingMovies: movies,
        ),
      ),
    );
  }

  Future<void> fetchPopularMovies() async {
    emit(state.copyWith(popularMoviesState: RequestState.loading, message: ''));
    final result = await getPopularMovies.execute();
    result.fold(
      (failure) => emit(
        state.copyWith(
          popularMoviesState: RequestState.error,
          message: failure.message,
        ),
      ),
      (movies) => emit(
        state.copyWith(
          popularMoviesState: RequestState.loaded,
          popularMovies: movies,
        ),
      ),
    );
  }

  Future<void> fetchTopRatedMovies() async {
    emit(
      state.copyWith(topRatedMoviesState: RequestState.loading, message: ''),
    );
    final result = await getTopRatedMovies.execute();
    result.fold(
      (failure) => emit(
        state.copyWith(
          topRatedMoviesState: RequestState.error,
          message: failure.message,
        ),
      ),
      (movies) => emit(
        state.copyWith(
          topRatedMoviesState: RequestState.loaded,
          topRatedMovies: movies,
        ),
      ),
    );
  }
}
