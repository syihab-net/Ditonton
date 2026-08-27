import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/domain/usecases/get_top_rated_movies.dart';
import 'package:ditonton/presentation/provider/listener_compat_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TopRatedMoviesNotifier extends Cubit<int> with ListenerCompatCubit {
  final GetTopRatedMovies getTopRatedMovies;

  TopRatedMoviesNotifier({required this.getTopRatedMovies}) : super(0);

  RequestState _requestState = RequestState.empty;
  RequestState get requestState => _requestState;

  List<Movie> _movies = [];
  List<Movie> get movies => _movies;

  String _message = '';
  String get message => _message;

  Future<void> fetchTopRatedMovies() async {
    _requestState = RequestState.loading;
    emit(state + 1);

    final result = await getTopRatedMovies.execute();

    result.fold(
      (failure) {
        _message = failure.message;
        _requestState = RequestState.error;
        emit(state + 1);
      },
      (moviesData) {
        _movies = moviesData;
        _requestState = RequestState.loaded;
        emit(state + 1);
      },
    );
  }
}
