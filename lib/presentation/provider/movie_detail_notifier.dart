import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/domain/entities/movie_detail.dart';
import 'package:ditonton/domain/usecases/get_movie_detail.dart';
import 'package:ditonton/domain/usecases/get_movie_recommendations.dart';
import 'package:ditonton/domain/usecases/get_watchlist_status.dart';
import 'package:ditonton/domain/usecases/remove_watchlist.dart';
import 'package:ditonton/domain/usecases/save_watchlist.dart';
import 'package:ditonton/presentation/provider/provider_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MovieDetailNotifier extends Cubit<MovieDetailState> {
  MovieDetailNotifier({
    required this.getMovieDetail,
    required this.getMovieRecommendations,
    required this.getWatchListStatus,
    required this.saveWatchlist,
    required this.removeWatchlist,
  }) : super(const MovieDetailState());

  static const watchlistAddSuccessMessage = 'Added to Watchlist';
  static const watchlistRemoveSuccessMessage = 'Removed from Watchlist';

  final GetMovieDetail getMovieDetail;
  final GetMovieRecommendations getMovieRecommendations;
  final GetWatchListStatus getWatchListStatus;
  final SaveWatchlist saveWatchlist;
  final RemoveWatchlist removeWatchlist;
  MovieDetail get movie => state.movie!;
  RequestState get movieState => state.movieState;
  List<Movie> get movieRecommendations => state.movieRecommendations;
  RequestState get recommendationState => state.recommendationState;
  String get message => state.message;
  bool get isAddedToWatchlist => state.isAddedToWatchlist;
  String get watchlistMessage => state.watchlistMessage;

  Future<void> fetchMovieDetail(int id) async {
    emit(
      state.copyWith(
        movieState: RequestState.loading,
        recommendationState: RequestState.loading,
        message: '',
      ),
    );
    final detailResult = await getMovieDetail.execute(id);
    final recommendationResult = await getMovieRecommendations.execute(id);

    detailResult.fold(
      (failure) => emit(
        state.copyWith(
          movieState: RequestState.error,
          message: failure.message,
        ),
      ),
      (movie) {
        emit(state.copyWith(movieState: RequestState.loaded, movie: movie));
      },
    );
    recommendationResult.fold(
      (failure) => emit(
        state.copyWith(
          recommendationState: RequestState.error,
          message: failure.message,
        ),
      ),
      (movies) => emit(
        state.copyWith(
          recommendationState: RequestState.loaded,
          movieRecommendations: movies,
        ),
      ),
    );
  }

  Future<void> addWatchlist(MovieDetail movie) async {
    final result = await saveWatchlist.execute(movie);
    result.fold(
      (failure) => emit(state.copyWith(watchlistMessage: failure.message)),
      (message) => emit(state.copyWith(watchlistMessage: message)),
    );
    await loadWatchlistStatus(movie.id);
  }

  Future<void> removeFromWatchlist(MovieDetail movie) async {
    final result = await removeWatchlist.execute(movie);
    result.fold(
      (failure) => emit(state.copyWith(watchlistMessage: failure.message)),
      (message) => emit(state.copyWith(watchlistMessage: message)),
    );
    await loadWatchlistStatus(movie.id);
  }

  Future<void> loadWatchlistStatus(int id) async {
    final isAdded = await getWatchListStatus.execute(id);
    emit(state.copyWith(isAddedToWatchlist: isAdded));
  }
}
