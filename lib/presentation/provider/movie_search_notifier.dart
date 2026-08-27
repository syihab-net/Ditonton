import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/domain/usecases/search_movies.dart';
import 'package:ditonton/presentation/provider/listener_compat_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MovieSearchNotifier extends Cubit<int> with ListenerCompatCubit {
  final SearchMovies searchMovies;

  MovieSearchNotifier({required this.searchMovies}) : super(0);

  RequestState _requestState = RequestState.empty;
  RequestState get requestState => _requestState;

  List<Movie> _searchResult = [];
  List<Movie> get searchResult => _searchResult;

  String _message = '';
  String get message => _message;

  Future<void> fetchMovieSearch(String query) async {
    _requestState = RequestState.loading;
    emit(state + 1);

    final result = await searchMovies.execute(query);
    result.fold(
      (failure) {
        _message = failure.message;
        _requestState = RequestState.error;
        emit(state + 1);
      },
      (data) {
        _searchResult = data;
        _requestState = RequestState.loaded;
        emit(state + 1);
      },
    );
  }
}
