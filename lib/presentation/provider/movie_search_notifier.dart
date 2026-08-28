import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/domain/usecases/search_movies.dart';
import 'package:ditonton/presentation/provider/provider_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MovieSearchNotifier extends Cubit<MovieCollectionState> {
  MovieSearchNotifier({required this.searchMovies})
    : super(const MovieCollectionState());

  final SearchMovies searchMovies;
  RequestState get requestState => state.status;
  List<Movie> get searchResult => state.movies;
  String get message => state.message;

  Future<void> fetchMovieSearch(String query) async {
    if (query.trim().isEmpty) {
      emit(const MovieCollectionState());
      return;
    }
    emit(state.copyWith(status: RequestState.loading, message: ''));
    final result = await searchMovies.execute(query.trim());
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
