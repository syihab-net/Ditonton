import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/domain/usecases/get_popular_movies.dart';
import 'package:ditonton/presentation/provider/listener_compat_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PopularMoviesNotifier extends Cubit<int> with ListenerCompatCubit {
  final GetPopularMovies getPopularMovies;

  PopularMoviesNotifier(this.getPopularMovies) : super(0);

  RequestState _requestState = RequestState.empty;
  RequestState get requestState => _requestState;

  List<Movie> _movies = [];
  List<Movie> get movies => _movies;

  String _message = '';
  String get message => _message;

  Future<void> fetchPopularMovies() async {
    _requestState = RequestState.loading;
    emit(state + 1);

    final result = await getPopularMovies.execute();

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
