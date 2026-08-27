import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/tv_season.dart';
import 'package:ditonton/domain/entities/tv_series.dart';
import 'package:ditonton/domain/entities/tv_series_detail.dart';
import 'package:ditonton/domain/usecases/tv_series_usecases.dart';
import 'package:ditonton/presentation/provider/listener_compat_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TVSeriesListNotifier extends Cubit<int> with ListenerCompatCubit {
  TVSeriesListNotifier({
    required this.getOnAirTVSeries,
    required this.getPopularTVSeries,
    required this.getTopRatedTVSeries,
  }) : super(0);

  final GetOnAirTVSeries getOnAirTVSeries;
  final GetPopularTVSeries getPopularTVSeries;
  final GetTopRatedTVSeries getTopRatedTVSeries;

  RequestState onAirState = RequestState.empty;
  RequestState popularState = RequestState.empty;
  RequestState topRatedState = RequestState.empty;
  List<TVSeries> onAir = const [];
  List<TVSeries> popular = const [];
  List<TVSeries> topRated = const [];
  String message = '';

  Future<void> fetchOnAirTVSeries() async {
    onAirState = RequestState.loading;
    emit(state + 1);
    final result = await getOnAirTVSeries.execute();
    result.fold(
      (failure) {
        message = failure.message;
        onAirState = RequestState.error;
      },
      (items) {
        onAir = items;
        onAirState = RequestState.loaded;
      },
    );
    emit(state + 1);
  }

  Future<void> fetchPopularTVSeries() async {
    popularState = RequestState.loading;
    emit(state + 1);
    final result = await getPopularTVSeries.execute();
    result.fold(
      (failure) {
        message = failure.message;
        popularState = RequestState.error;
      },
      (items) {
        popular = items;
        popularState = RequestState.loaded;
      },
    );
    emit(state + 1);
  }

  Future<void> fetchTopRatedTVSeries() async {
    topRatedState = RequestState.loading;
    emit(state + 1);
    final result = await getTopRatedTVSeries.execute();
    result.fold(
      (failure) {
        message = failure.message;
        topRatedState = RequestState.error;
      },
      (items) {
        topRated = items;
        topRatedState = RequestState.loaded;
      },
    );
    emit(state + 1);
  }
}

class TVSeriesDetailNotifier extends Cubit<int> with ListenerCompatCubit {
  TVSeriesDetailNotifier({
    required this.getDetail,
    required this.getRecommendations,
    required this.getSeasonDetail,
    required this.getWatchlistStatus,
    required this.saveWatchlist,
    required this.removeWatchlist,
  }) : super(0);

  static const watchlistAddSuccessMessage = 'Added to Watchlist';
  static const watchlistRemoveSuccessMessage = 'Removed from Watchlist';

  final GetTVSeriesDetail getDetail;
  final GetTVSeriesRecommendations getRecommendations;
  final GetTVSeasonDetail getSeasonDetail;
  final GetTVSeriesWatchlistStatus getWatchlistStatus;
  final SaveTVSeriesWatchlist saveWatchlist;
  final RemoveTVSeriesWatchlist removeWatchlist;

  RequestState detailState = RequestState.empty;
  RequestState recommendationState = RequestState.empty;
  RequestState seasonState = RequestState.empty;
  TVSeriesDetail? tvSeries;
  TVSeason? selectedSeason;
  List<TVSeries> recommendations = const [];
  bool isAddedToWatchlist = false;
  String message = '';
  String watchlistMessage = '';

  Future<void> fetchTVSeriesDetail(int id) async {
    detailState = RequestState.loading;
    recommendationState = RequestState.loading;
    emit(state + 1);

    final detailResult = await getDetail.execute(id);
    final recommendationResult = await getRecommendations.execute(id);

    detailResult.fold(
      (failure) {
        message = failure.message;
        detailState = RequestState.error;
      },
      (detail) {
        tvSeries = detail;
        detailState = RequestState.loaded;
      },
    );
    recommendationResult.fold(
      (failure) {
        message = failure.message;
        recommendationState = RequestState.error;
      },
      (items) {
        recommendations = items;
        recommendationState = RequestState.loaded;
      },
    );
    emit(state + 1);

    final seasons = tvSeries?.seasons.where(
      (season) => season.seasonNumber > 0,
    );
    if (seasons != null && seasons.isNotEmpty) {
      await fetchSeason(id, seasons.first.seasonNumber);
    }
  }

  Future<void> fetchSeason(int tvSeriesId, int seasonNumber) async {
    seasonState = RequestState.loading;
    emit(state + 1);
    final result = await getSeasonDetail.execute(tvSeriesId, seasonNumber);
    result.fold(
      (failure) {
        message = failure.message;
        seasonState = RequestState.error;
      },
      (season) {
        selectedSeason = season;
        seasonState = RequestState.loaded;
      },
    );
    emit(state + 1);
  }

  Future<void> loadWatchlistStatus(int id) async {
    isAddedToWatchlist = await getWatchlistStatus.execute(id);
    emit(state + 1);
  }

  Future<void> addWatchlist(TVSeriesDetail item) async {
    final result = await saveWatchlist.execute(item);
    result.fold(
      (failure) => watchlistMessage = failure.message,
      (message) => watchlistMessage = message,
    );
    await loadWatchlistStatus(item.id);
  }

  Future<void> removeFromWatchlist(TVSeriesDetail item) async {
    final result = await removeWatchlist.execute(item);
    result.fold(
      (failure) => watchlistMessage = failure.message,
      (message) => watchlistMessage = message,
    );
    await loadWatchlistStatus(item.id);
  }
}

class TVSeriesSearchNotifier extends Cubit<int> with ListenerCompatCubit {
  TVSeriesSearchNotifier(this.searchTVSeries) : super(0);
  final SearchTVSeries searchTVSeries;

  RequestState requestState = RequestState.empty;
  List<TVSeries> searchResult = const [];
  String message = '';

  Future<void> fetchTVSeriesSearch(String query) async {
    if (query.trim().isEmpty) {
      searchResult = const [];
      requestState = RequestState.empty;
      emit(state + 1);
      return;
    }
    requestState = RequestState.loading;
    emit(state + 1);
    final result = await searchTVSeries.execute(query.trim());
    result.fold(
      (failure) {
        message = failure.message;
        requestState = RequestState.error;
      },
      (items) {
        searchResult = items;
        requestState = RequestState.loaded;
      },
    );
    emit(state + 1);
  }
}

class WatchlistTVSeriesNotifier extends Cubit<int> with ListenerCompatCubit {
  WatchlistTVSeriesNotifier(this.getWatchlistTVSeries) : super(0);
  final GetWatchlistTVSeries getWatchlistTVSeries;

  RequestState requestState = RequestState.empty;
  List<TVSeries> watchlist = const [];
  String message = '';

  Future<void> fetchWatchlistTVSeries() async {
    requestState = RequestState.loading;
    emit(state + 1);
    final result = await getWatchlistTVSeries.execute();
    result.fold(
      (failure) {
        message = failure.message;
        requestState = RequestState.error;
      },
      (items) {
        watchlist = items;
        requestState = RequestState.loaded;
      },
    );
    emit(state + 1);
  }
}
