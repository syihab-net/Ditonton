import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/tv_season.dart';
import 'package:ditonton/domain/entities/tv_series.dart';
import 'package:ditonton/domain/entities/tv_series_detail.dart';
import 'package:ditonton/domain/usecases/tv_series_usecases.dart';
import 'package:flutter/foundation.dart';

class TVSeriesListNotifier extends ChangeNotifier {
  TVSeriesListNotifier({
    required this.getOnAirTVSeries,
    required this.getPopularTVSeries,
    required this.getTopRatedTVSeries,
  });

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
    notifyListeners();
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
    notifyListeners();
  }

  Future<void> fetchPopularTVSeries() async {
    popularState = RequestState.loading;
    notifyListeners();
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
    notifyListeners();
  }

  Future<void> fetchTopRatedTVSeries() async {
    topRatedState = RequestState.loading;
    notifyListeners();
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
    notifyListeners();
  }
}

class TVSeriesDetailNotifier extends ChangeNotifier {
  TVSeriesDetailNotifier({
    required this.getDetail,
    required this.getRecommendations,
    required this.getSeasonDetail,
    required this.getWatchlistStatus,
    required this.saveWatchlist,
    required this.removeWatchlist,
  });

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
    notifyListeners();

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
    notifyListeners();

    final seasons = tvSeries?.seasons.where(
      (season) => season.seasonNumber > 0,
    );
    if (seasons != null && seasons.isNotEmpty) {
      await fetchSeason(id, seasons.first.seasonNumber);
    }
  }

  Future<void> fetchSeason(int tvSeriesId, int seasonNumber) async {
    seasonState = RequestState.loading;
    notifyListeners();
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
    notifyListeners();
  }

  Future<void> loadWatchlistStatus(int id) async {
    isAddedToWatchlist = await getWatchlistStatus.execute(id);
    notifyListeners();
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

class TVSeriesSearchNotifier extends ChangeNotifier {
  TVSeriesSearchNotifier(this.searchTVSeries);
  final SearchTVSeries searchTVSeries;

  RequestState state = RequestState.empty;
  List<TVSeries> searchResult = const [];
  String message = '';

  Future<void> fetchTVSeriesSearch(String query) async {
    if (query.trim().isEmpty) {
      searchResult = const [];
      state = RequestState.empty;
      notifyListeners();
      return;
    }
    state = RequestState.loading;
    notifyListeners();
    final result = await searchTVSeries.execute(query.trim());
    result.fold(
      (failure) {
        message = failure.message;
        state = RequestState.error;
      },
      (items) {
        searchResult = items;
        state = RequestState.loaded;
      },
    );
    notifyListeners();
  }
}

class WatchlistTVSeriesNotifier extends ChangeNotifier {
  WatchlistTVSeriesNotifier(this.getWatchlistTVSeries);
  final GetWatchlistTVSeries getWatchlistTVSeries;

  RequestState state = RequestState.empty;
  List<TVSeries> watchlist = const [];
  String message = '';

  Future<void> fetchWatchlistTVSeries() async {
    state = RequestState.loading;
    notifyListeners();
    final result = await getWatchlistTVSeries.execute();
    result.fold(
      (failure) {
        message = failure.message;
        state = RequestState.error;
      },
      (items) {
        watchlist = items;
        state = RequestState.loaded;
      },
    );
    notifyListeners();
  }
}
