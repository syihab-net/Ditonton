import 'package:dartz/dartz.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/genre.dart';
import 'package:ditonton/domain/entities/tv_season.dart';
import 'package:ditonton/domain/entities/tv_series.dart';
import 'package:ditonton/domain/entities/tv_series_detail.dart';
import 'package:ditonton/domain/repositories/tv_series_repository.dart';
import 'package:ditonton/domain/usecases/tv_series_usecases.dart';
import 'package:ditonton/presentation/provider/tv_series_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

const item = TVSeries(
  id: 1,
  name: 'Series',
  overview: 'Overview',
  posterPath: '/poster.jpg',
  backdropPath: null,
  firstAirDate: '2024-01-01',
  genreIds: [18],
  originalName: 'Series',
  popularity: 1,
  voteAverage: 8,
  voteCount: 10,
);

final detail = TVSeriesDetail(
  id: 1,
  name: 'Series',
  overview: 'Overview',
  posterPath: '/poster.jpg',
  backdropPath: null,
  firstAirDate: '2024-01-01',
  genres: [Genre(id: 18, name: 'Drama')],
  numberOfEpisodes: 8,
  numberOfSeasons: 1,
  episodeRunTime: const [45],
  seasons: const [
    TVSeason(
      id: 10,
      name: 'Season 1',
      overview: '',
      posterPath: null,
      airDate: null,
      episodeCount: 1,
      seasonNumber: 1,
    ),
  ],
  voteAverage: 8,
  voteCount: 10,
);

class ConfigurableRepository implements TVSeriesRepository {
  Failure? failure;
  bool added = false;

  Either<Failure, List<TVSeries>> get listResult =>
      failure == null ? const Right([item]) : Left(failure!);

  @override
  Future<Either<Failure, List<TVSeries>>> getOnAirTVSeries() async =>
      listResult;
  @override
  Future<Either<Failure, List<TVSeries>>> getPopularTVSeries() async =>
      listResult;
  @override
  Future<Either<Failure, List<TVSeries>>> getTopRatedTVSeries() async =>
      listResult;
  @override
  Future<Either<Failure, List<TVSeries>>> getTVSeriesRecommendations(
    int id,
  ) async => listResult;
  @override
  Future<Either<Failure, List<TVSeries>>> searchTVSeries(String query) async =>
      listResult;
  @override
  Future<Either<Failure, List<TVSeries>>> getWatchlistTVSeries() async =>
      listResult;

  @override
  Future<Either<Failure, TVSeriesDetail>> getTVSeriesDetail(int id) async =>
      failure == null ? Right(detail) : Left(failure!);

  @override
  Future<Either<Failure, TVSeason>> getTVSeasonDetail(
    int tvSeriesId,
    int seasonNumber,
  ) async {
    return failure == null
        ? const Right(
            TVSeason(
              id: 10,
              name: 'Season 1',
              overview: '',
              posterPath: null,
              airDate: null,
              episodeCount: 1,
              seasonNumber: 1,
              episodes: [
                TVEpisode(
                  id: 11,
                  name: 'Pilot',
                  overview: 'Episode overview',
                  stillPath: null,
                  airDate: null,
                  episodeNumber: 1,
                  seasonNumber: 1,
                  runtime: 45,
                  voteAverage: 8,
                ),
              ],
            ),
          )
        : Left(failure!);
  }

  @override
  Future<bool> isAddedToWatchlist(int id) async => added;

  @override
  Future<Either<Failure, String>> saveWatchlist(TVSeriesDetail tvSeries) async {
    if (failure != null) return Left(failure!);
    added = true;
    return const Right('Added to Watchlist');
  }

  @override
  Future<Either<Failure, String>> removeWatchlist(
    TVSeriesDetail tvSeries,
  ) async {
    if (failure != null) return Left(failure!);
    added = false;
    return const Right('Removed from Watchlist');
  }
}

void main() {
  late ConfigurableRepository repository;

  setUp(() => repository = ConfigurableRepository());

  TVSeriesListNotifier listNotifier() => TVSeriesListNotifier(
    getOnAirTVSeries: GetOnAirTVSeries(repository),
    getPopularTVSeries: GetPopularTVSeries(repository),
    getTopRatedTVSeries: GetTopRatedTVSeries(repository),
  );

  TVSeriesDetailNotifier detailNotifier() => TVSeriesDetailNotifier(
    getDetail: GetTVSeriesDetail(repository),
    getRecommendations: GetTVSeriesRecommendations(repository),
    getSeasonDetail: GetTVSeasonDetail(repository),
    getWatchlistStatus: GetTVSeriesWatchlistStatus(repository),
    saveWatchlist: SaveTVSeriesWatchlist(repository),
    removeWatchlist: RemoveTVSeriesWatchlist(repository),
  );

  test('list notifier loads all three TV lists', () async {
    final notifier = listNotifier();
    await notifier.fetchOnAirTVSeries();
    await notifier.fetchPopularTVSeries();
    await notifier.fetchTopRatedTVSeries();

    expect(notifier.onAirState, RequestState.loaded);
    expect(notifier.popularState, RequestState.loaded);
    expect(notifier.topRatedState, RequestState.loaded);
    expect(notifier.onAir, [item]);
  });

  test('list notifier exposes a failure message', () async {
    repository.failure = ServerFailure('failed');
    final notifier = listNotifier();
    await notifier.fetchOnAirTVSeries();
    await notifier.fetchPopularTVSeries();
    await notifier.fetchTopRatedTVSeries();

    expect(notifier.onAirState, RequestState.error);
    expect(notifier.popularState, RequestState.error);
    expect(notifier.topRatedState, RequestState.error);
    expect(notifier.message, 'failed');
  });

  test(
    'detail notifier loads detail, recommendation, and toggles watchlist',
    () async {
      final notifier = detailNotifier();
      await notifier.fetchTVSeriesDetail(1);
      expect(notifier.detailState, RequestState.loaded);
      expect(notifier.recommendationState, RequestState.loaded);
      expect(notifier.tvSeries, detail);
      expect(notifier.recommendations, [item]);
      expect(notifier.seasonState, RequestState.loaded);
      expect(notifier.selectedSeason?.episodes.first.name, 'Pilot');

      await notifier.addWatchlist(detail);
      expect(notifier.isAddedToWatchlist, isTrue);
      expect(notifier.watchlistMessage, 'Added to Watchlist');
      await notifier.removeFromWatchlist(detail);
      expect(notifier.isAddedToWatchlist, isFalse);
      expect(notifier.watchlistMessage, 'Removed from Watchlist');
    },
  );

  test('detail notifier exposes failures', () async {
    repository.failure = ServerFailure('failed');
    final notifier = detailNotifier();
    await notifier.fetchTVSeriesDetail(1);
    expect(notifier.detailState, RequestState.error);
    expect(notifier.recommendationState, RequestState.error);
    await notifier.addWatchlist(detail);
    expect(notifier.watchlistMessage, 'failed');
    await notifier.removeFromWatchlist(detail);
    expect(notifier.watchlistMessage, 'failed');
  });

  test('search notifier handles empty, success, and failure states', () async {
    final notifier = TVSeriesSearchNotifier(SearchTVSeries(repository));
    await notifier.fetchTVSeriesSearch('  ');
    expect(notifier.requestState, RequestState.empty);
    await notifier.fetchTVSeriesSearch('Series');
    expect(notifier.requestState, RequestState.loaded);
    expect(notifier.searchResult, [item]);

    repository.failure = ServerFailure('failed');
    await notifier.fetchTVSeriesSearch('Series');
    expect(notifier.requestState, RequestState.error);
  });

  test('watchlist notifier handles success and failure', () async {
    final notifier = WatchlistTVSeriesNotifier(
      GetWatchlistTVSeries(repository),
    );
    await notifier.fetchWatchlistTVSeries();
    expect(notifier.requestState, RequestState.loaded);
    expect(notifier.watchlist, [item]);

    repository.failure = ServerFailure('failed');
    await notifier.fetchWatchlistTVSeries();
    expect(notifier.requestState, RequestState.error);
    expect(notifier.message, 'failed');
  });
}
