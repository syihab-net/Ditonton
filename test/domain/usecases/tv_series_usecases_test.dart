import 'package:dartz/dartz.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/domain/entities/genre.dart';
import 'package:ditonton/domain/entities/tv_season.dart';
import 'package:ditonton/domain/entities/tv_series.dart';
import 'package:ditonton/domain/entities/tv_series_detail.dart';
import 'package:ditonton/domain/repositories/tv_series_repository.dart';
import 'package:ditonton/domain/usecases/tv_series_usecases.dart';
import 'package:flutter_test/flutter_test.dart';

const testTv = TVSeries(
  id: 1,
  name: 'A Series',
  overview: 'Overview',
  posterPath: '/poster.jpg',
  backdropPath: '/backdrop.jpg',
  firstAirDate: '2024-01-01',
  genreIds: [18],
  originalName: 'A Series',
  popularity: 1,
  voteAverage: 8,
  voteCount: 10,
);

final testDetail = TVSeriesDetail(
  id: 1,
  name: 'A Series',
  overview: 'Overview',
  posterPath: '/poster.jpg',
  backdropPath: '/backdrop.jpg',
  firstAirDate: '2024-01-01',
  genres: [Genre(id: 18, name: 'Drama')],
  numberOfEpisodes: 8,
  numberOfSeasons: 1,
  episodeRunTime: [45],
  seasons: const [],
  voteAverage: 8,
  voteCount: 10,
);

class FakeTVSeriesRepository implements TVSeriesRepository {
  int? requestedId;
  String? requestedQuery;
  TVSeriesDetail? watchlistItem;

  @override
  Future<Either<Failure, List<TVSeries>>> getOnAirTVSeries() async =>
      const Right([testTv]);
  @override
  Future<Either<Failure, List<TVSeries>>> getPopularTVSeries() async =>
      const Right([testTv]);
  @override
  Future<Either<Failure, List<TVSeries>>> getTopRatedTVSeries() async =>
      const Right([testTv]);
  @override
  Future<Either<Failure, TVSeriesDetail>> getTVSeriesDetail(int id) async {
    requestedId = id;
    return Right(testDetail);
  }

  @override
  Future<Either<Failure, TVSeason>> getTVSeasonDetail(
    int tvSeriesId,
    int seasonNumber,
  ) async {
    requestedId = tvSeriesId;
    return const Right(
      TVSeason(
        id: 10,
        name: 'Season 1',
        overview: '',
        posterPath: null,
        airDate: null,
        episodeCount: 0,
        seasonNumber: 1,
      ),
    );
  }

  @override
  Future<Either<Failure, List<TVSeries>>> getTVSeriesRecommendations(
    int id,
  ) async {
    requestedId = id;
    return const Right([testTv]);
  }

  @override
  Future<Either<Failure, List<TVSeries>>> searchTVSeries(String query) async {
    requestedQuery = query;
    return const Right([testTv]);
  }

  @override
  Future<Either<Failure, String>> saveWatchlist(TVSeriesDetail tvSeries) async {
    watchlistItem = tvSeries;
    return const Right('Added to Watchlist');
  }

  @override
  Future<Either<Failure, String>> removeWatchlist(
    TVSeriesDetail tvSeries,
  ) async {
    watchlistItem = tvSeries;
    return const Right('Removed from Watchlist');
  }

  @override
  Future<bool> isAddedToWatchlist(int id) async {
    requestedId = id;
    return true;
  }

  @override
  Future<Either<Failure, List<TVSeries>>> getWatchlistTVSeries() async =>
      const Right([testTv]);
}

void main() {
  late FakeTVSeriesRepository repository;

  setUp(() => repository = FakeTVSeriesRepository());

  test('list use cases return their repository results', () async {
    expect(await GetOnAirTVSeries(repository).execute(), const Right([testTv]));
    expect(
      await GetPopularTVSeries(repository).execute(),
      const Right([testTv]),
    );
    expect(
      await GetTopRatedTVSeries(repository).execute(),
      const Right([testTv]),
    );
    expect(
      await GetWatchlistTVSeries(repository).execute(),
      const Right([testTv]),
    );
  });

  test('detail and recommendation use cases forward the id', () async {
    expect(await GetTVSeriesDetail(repository).execute(1), Right(testDetail));
    expect(repository.requestedId, 1);
    expect(
      await GetTVSeriesRecommendations(repository).execute(2),
      const Right([testTv]),
    );
    expect(repository.requestedId, 2);

    final seasonResult = await GetTVSeasonDetail(repository).execute(3, 1);
    expect(
      seasonResult.getOrElse(() => throw StateError('failed')).name,
      'Season 1',
    );
    expect(repository.requestedId, 3);
  });

  test('season detail use case forwards TV and season numbers', () async {
    final result = await GetTVSeasonDetail(repository).execute(1, 1);

    expect(result.isRight(), isTrue);
    expect(result.getOrElse(() => throw StateError('failed')).seasonNumber, 1);
    expect(repository.requestedId, 1);
  });

  test('search use case forwards query', () async {
    expect(
      await SearchTVSeries(repository).execute('A Series'),
      const Right([testTv]),
    );
    expect(repository.requestedQuery, 'A Series');
  });

  test('watchlist use cases forward item and id', () async {
    expect(
      await SaveTVSeriesWatchlist(repository).execute(testDetail),
      const Right('Added to Watchlist'),
    );
    expect(repository.watchlistItem, testDetail);
    expect(
      await RemoveTVSeriesWatchlist(repository).execute(testDetail),
      const Right('Removed from Watchlist'),
    );
    expect(await GetTVSeriesWatchlistStatus(repository).execute(1), isTrue);
    expect(repository.requestedId, 1);
  });
}
