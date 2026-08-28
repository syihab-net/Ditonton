import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/tv_season.dart';
import 'package:ditonton/domain/entities/tv_series.dart';
import 'package:ditonton/domain/entities/tv_series_detail.dart';
import 'package:ditonton/domain/usecases/tv_series_usecases.dart';
import 'package:ditonton/presentation/provider/provider_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TVSeriesListNotifier extends Cubit<TVSeriesListState> {
  TVSeriesListNotifier({
    required this.getOnAirTVSeries,
    required this.getPopularTVSeries,
    required this.getTopRatedTVSeries,
  }) : super(const TVSeriesListState());

  final GetOnAirTVSeries getOnAirTVSeries;
  final GetPopularTVSeries getPopularTVSeries;
  final GetTopRatedTVSeries getTopRatedTVSeries;
  RequestState get onAirState => state.onAirState;
  RequestState get popularState => state.popularState;
  RequestState get topRatedState => state.topRatedState;
  List<TVSeries> get onAir => state.onAir;
  List<TVSeries> get popular => state.popular;
  List<TVSeries> get topRated => state.topRated;
  String get message => state.message;

  Future<void> fetchOnAirTVSeries() async {
    emit(state.copyWith(onAirState: RequestState.loading, message: ''));
    final result = await getOnAirTVSeries.execute();
    result.fold(
      (failure) => emit(
        state.copyWith(
          onAirState: RequestState.error,
          message: failure.message,
        ),
      ),
      (items) {
        emit(state.copyWith(onAirState: RequestState.loaded, onAir: items));
      },
    );
  }

  Future<void> fetchPopularTVSeries() async {
    emit(state.copyWith(popularState: RequestState.loading, message: ''));
    final result = await getPopularTVSeries.execute();
    result.fold(
      (failure) => emit(
        state.copyWith(
          popularState: RequestState.error,
          message: failure.message,
        ),
      ),
      (items) => emit(
        state.copyWith(popularState: RequestState.loaded, popular: items),
      ),
    );
  }

  Future<void> fetchTopRatedTVSeries() async {
    emit(state.copyWith(topRatedState: RequestState.loading, message: ''));
    final result = await getTopRatedTVSeries.execute();
    result.fold(
      (failure) => emit(
        state.copyWith(
          topRatedState: RequestState.error,
          message: failure.message,
        ),
      ),
      (items) => emit(
        state.copyWith(topRatedState: RequestState.loaded, topRated: items),
      ),
    );
  }
}

class TVSeriesDetailNotifier extends Cubit<TVSeriesDetailState> {
  TVSeriesDetailNotifier({
    required this.getDetail,
    required this.getRecommendations,
    required this.getSeasonDetail,
    required this.getWatchlistStatus,
    required this.saveWatchlist,
    required this.removeWatchlist,
  }) : super(const TVSeriesDetailState());

  static const watchlistAddSuccessMessage = 'Added to Watchlist';
  static const watchlistRemoveSuccessMessage = 'Removed from Watchlist';

  final GetTVSeriesDetail getDetail;
  final GetTVSeriesRecommendations getRecommendations;
  final GetTVSeasonDetail getSeasonDetail;
  final GetTVSeriesWatchlistStatus getWatchlistStatus;
  final SaveTVSeriesWatchlist saveWatchlist;
  final RemoveTVSeriesWatchlist removeWatchlist;
  RequestState get detailState => state.detailState;
  RequestState get recommendationState => state.recommendationState;
  RequestState get seasonState => state.seasonState;
  TVSeriesDetail? get tvSeries => state.tvSeries;
  TVSeason? get selectedSeason => state.selectedSeason;
  List<TVSeries> get recommendations => state.recommendations;
  bool get isAddedToWatchlist => state.isAddedToWatchlist;
  String get message => state.message;
  String get watchlistMessage => state.watchlistMessage;

  Future<void> fetchTVSeriesDetail(int id) async {
    emit(
      state.copyWith(
        detailState: RequestState.loading,
        recommendationState: RequestState.loading,
        message: '',
      ),
    );
    final detailResult = await getDetail.execute(id);
    final recommendationResult = await getRecommendations.execute(id);

    detailResult.fold(
      (failure) => emit(
        state.copyWith(
          detailState: RequestState.error,
          message: failure.message,
        ),
      ),
      (detail) => emit(
        state.copyWith(detailState: RequestState.loaded, tvSeries: detail),
      ),
    );
    recommendationResult.fold(
      (failure) => emit(
        state.copyWith(
          recommendationState: RequestState.error,
          message: failure.message,
        ),
      ),
      (items) => emit(
        state.copyWith(
          recommendationState: RequestState.loaded,
          recommendations: items,
        ),
      ),
    );

    final seasons = state.tvSeries?.seasons.where(
      (season) => season.seasonNumber > 0,
    );
    if (seasons != null && seasons.isNotEmpty) {
      await fetchSeason(id, seasons.first.seasonNumber);
    }
  }

  Future<void> fetchSeason(int tvSeriesID, int seasonNumber) async {
    emit(state.copyWith(seasonState: RequestState.loading, message: ''));
    final result = await getSeasonDetail.execute(tvSeriesID, seasonNumber);
    result.fold(
      (failure) => emit(
        state.copyWith(
          seasonState: RequestState.error,
          message: failure.message,
        ),
      ),
      (season) => emit(
        state.copyWith(
          seasonState: RequestState.loaded,
          selectedSeason: season,
        ),
      ),
    );
  }

  Future<void> loadWatchlistStatus(int id) async {
    final isAdded = await getWatchlistStatus.execute(id);
    emit(state.copyWith(isAddedToWatchlist: isAdded));
  }

  Future<void> addWatchlist(TVSeriesDetail item) async {
    final result = await saveWatchlist.execute(item);
    result.fold(
      (failure) => emit(state.copyWith(watchlistMessage: failure.message)),
      (message) => emit(state.copyWith(watchlistMessage: message)),
    );
    await loadWatchlistStatus(item.id);
  }

  Future<void> removeFromWatchlist(TVSeriesDetail item) async {
    final result = await removeWatchlist.execute(item);
    result.fold(
      (failure) => emit(state.copyWith(watchlistMessage: failure.message)),
      (message) => emit(state.copyWith(watchlistMessage: message)),
    );
    await loadWatchlistStatus(item.id);
  }
}

class TVSeriesSearchNotifier extends Cubit<TVSeriesCollectionState> {
  TVSeriesSearchNotifier(this.searchTVSeries)
    : super(const TVSeriesCollectionState());

  final SearchTVSeries searchTVSeries;
  RequestState get requestState => state.status;
  List<TVSeries> get searchResult => state.items;
  String get message => state.message;

  Future<void> fetchTVSeriesSearch(String query) async {
    if (query.trim().isEmpty) {
      emit(const TVSeriesCollectionState());
      return;
    }
    emit(state.copyWith(status: RequestState.loading, message: ''));
    final result = await searchTVSeries.execute(query.trim());
    result.fold(
      (failure) => emit(
        state.copyWith(status: RequestState.error, message: failure.message),
      ),
      (items) {
        emit(state.copyWith(status: RequestState.loaded, items: items));
      },
    );
  }
}

class WatchlistTVSeriesNotifier extends Cubit<TVSeriesCollectionState> {
  WatchlistTVSeriesNotifier(this.getWatchlistTVSeries)
    : super(const TVSeriesCollectionState());

  final GetWatchlistTVSeries getWatchlistTVSeries;
  RequestState get requestState => state.status;
  List<TVSeries> get watchlist => state.items;
  String get message => state.message;

  Future<void> fetchWatchlistTVSeries() async {
    emit(state.copyWith(status: RequestState.loading, message: ''));
    final result = await getWatchlistTVSeries.execute();
    result.fold(
      (failure) => emit(
        state.copyWith(status: RequestState.error, message: failure.message),
      ),
      (items) {
        emit(state.copyWith(status: RequestState.loaded, items: items));
      },
    );
  }
}
