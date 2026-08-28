import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/domain/usecases/get_watchlist_movies.dart';
import 'package:ditonton/presentation/provider/provider_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WatchlistMovieNotifier extends Cubit<MovieCollectionState> {
  WatchlistMovieNotifier({required this.getWatchlistMovies})
    : super(const MovieCollectionState());

  final GetWatchlistMovies getWatchlistMovies;
  RequestState get watchlistState => state.status;
  List<Movie> get watchlistMovies => state.movies;
  String get message => state.message;

  Future<void> fetchWatchlistMovies() async {
    emit(state.copyWith(status: RequestState.loading, message: ''));
    final result = await getWatchlistMovies.execute();
    result.fold(
      (failure) => emit(
        state.copyWith(status: RequestState.error, message: failure.message),
      ),
      (movies) {
        emit(state.copyWith(status: RequestState.loaded, movies: movies));
      },
    );
  }
}
