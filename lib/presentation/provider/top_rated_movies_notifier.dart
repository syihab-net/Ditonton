import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/domain/usecases/get_top_rated_movies.dart';
import 'package:ditonton/presentation/provider/provider_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TopRatedMoviesNotifier extends Cubit<MovieCollectionState> {
  TopRatedMoviesNotifier({required this.getTopRatedMovies})
    : super(const MovieCollectionState());

  final GetTopRatedMovies getTopRatedMovies;
  RequestState get requestState => state.status;
  List<Movie> get movies => state.movies;
  String get message => state.message;

  Future<void> fetchTopRatedMovies() async {
    emit(state.copyWith(status: RequestState.loading, message: ''));
    final result = await getTopRatedMovies.execute();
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
