import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:ditonton/common/exception.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/data/datasources/tv_series_local_data_source.dart';
import 'package:ditonton/data/datasources/tv_series_remote_data_source.dart';
import 'package:ditonton/data/models/genre_model.dart';
import 'package:ditonton/data/models/tv_season_model.dart';
import 'package:ditonton/data/models/tv_series_model.dart';
import 'package:ditonton/data/repositories/tv_series_repository_impl.dart';
import 'package:ditonton/domain/entities/tv_series_detail.dart';
import 'package:flutter_test/flutter_test.dart';

const model = TVSeriesModel(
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

final detailResponse = TVSeriesDetailResponse(
  id: 1,
  name: 'Series',
  overview: 'Overview',
  posterPath: '/poster.jpg',
  backdropPath: null,
  firstAirDate: '2024-01-01',
  genres: [GenreModel(id: 18, name: 'Drama')],
  numberOfEpisodes: 8,
  numberOfSeasons: 1,
  episodeRunTime: const [45],
  seasons: const [],
  voteAverage: 8,
  voteCount: 10,
);

class FakeRemoteDataSource implements TVSeriesRemoteDataSource {
  Object? error;
  Future<List<TVSeriesModel>> result() async {
    if (error != null) throw error!;
    return const [model];
  }

  @override
  Future<List<TVSeriesModel>> getOnAirTVSeries() => result();
  @override
  Future<List<TVSeriesModel>> getPopularTVSeries() => result();
  @override
  Future<List<TVSeriesModel>> getTopRatedTVSeries() => result();
  @override
  Future<List<TVSeriesModel>> getTVSeriesRecommendations(int id) => result();
  @override
  Future<List<TVSeriesModel>> searchTVSeries(String query) => result();
  @override
  Future<TVSeriesDetailResponse> getTVSeriesDetail(int id) async {
    if (error != null) throw error!;
    return detailResponse;
  }

  @override
  Future<TVSeasonModel> getTVSeasonDetail(
    int tvSeriesId,
    int seasonNumber,
  ) async {
    if (error != null) throw error!;
    return const TVSeasonModel(
      id: 10,
      name: 'Season 1',
      overview: '',
      posterPath: null,
      airDate: null,
      episodeCount: 0,
      seasonNumber: 1,
    );
  }
}

class FakeLocalDataSource implements TVSeriesLocalDataSource {
  bool exists = false;
  bool fail = false;
  final table = const TVSeriesTable(
    id: 1,
    name: 'Series',
    overview: 'Overview',
    posterPath: '/poster.jpg',
  );

  @override
  Future<TVSeriesTable?> getTVSeriesById(int id) async => exists ? table : null;
  @override
  Future<List<TVSeriesTable>> getWatchlistTVSeries() async => [table];
  @override
  Future<String> insertWatchlist(TVSeriesTable tvSeries) async {
    if (fail) throw DatabaseException('failed');
    exists = true;
    return 'Added to Watchlist';
  }

  @override
  Future<String> removeWatchlist(TVSeriesTable tvSeries) async {
    if (fail) throw DatabaseException('failed');
    exists = false;
    return 'Removed from Watchlist';
  }
}

void main() {
  late FakeRemoteDataSource remote;
  late FakeLocalDataSource local;
  late TVSeriesRepositoryImpl repository;

  setUp(() {
    remote = FakeRemoteDataSource();
    local = FakeLocalDataSource();
    repository = TVSeriesRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: local,
    );
  });

  test('maps all remote TV lists to entities', () async {
    expect(
      (await repository.getOnAirTVSeries()).getOrElse(() => []),
      hasLength(1),
    );
    expect(
      (await repository.getPopularTVSeries()).getOrElse(() => []),
      hasLength(1),
    );
    expect(
      (await repository.getTopRatedTVSeries()).getOrElse(() => []),
      hasLength(1),
    );
    expect(
      (await repository.getTVSeriesRecommendations(1)).getOrElse(() => []),
      hasLength(1),
    );
    expect(
      (await repository.searchTVSeries('Series')).getOrElse(() => []),
      hasLength(1),
    );
  });

  test('maps TV detail response to entity', () async {
    final result = await repository.getTVSeriesDetail(1);
    expect(result.getOrElse(() => throw StateError('failed')).name, 'Series');
  });

  test('maps TV season response to entity', () async {
    final result = await repository.getTVSeasonDetail(1, 1);
    final season = result.getOrElse(() => throw StateError('failed'));

    expect(season.name, 'Season 1');
    expect(season.seasonNumber, 1);
  });

  test('maps server and connection exceptions to failures', () async {
    remote.error = ServerException();
    expect(await repository.getPopularTVSeries(), Left(ServerFailure('')));
    expect(await repository.getTVSeriesDetail(1), Left(ServerFailure('')));
    expect(await repository.getTVSeasonDetail(1, 1), Left(ServerFailure('')));

    remote.error = const SocketException('offline');
    expect(
      await repository.getTopRatedTVSeries(),
      Left(ConnectionFailure('Failed to connect to the network')),
    );
    expect(
      await repository.getTVSeriesDetail(1),
      Left(ConnectionFailure('Failed to connect to the network')),
    );
    expect(
      await repository.getTVSeasonDetail(1, 1),
      Left(ConnectionFailure('Failed to connect to the network')),
    );
  });

  test('saves, checks, lists, and removes local watchlist', () async {
    final TVSeriesDetail detail = detailResponse.toEntity();
    expect(
      (await repository.saveWatchlist(detail)).getOrElse(() => ''),
      'Added to Watchlist',
    );
    expect(await repository.isAddedToWatchlist(1), isTrue);
    expect(
      (await repository.getWatchlistTVSeries()).getOrElse(() => []),
      hasLength(1),
    );
    expect(
      (await repository.removeWatchlist(detail)).getOrElse(() => ''),
      'Removed from Watchlist',
    );
    expect(await repository.isAddedToWatchlist(1), isFalse);
  });

  test('maps local database exceptions to DatabaseFailure', () async {
    local.fail = true;
    final detail = detailResponse.toEntity();
    expect(
      await repository.saveWatchlist(detail),
      Left(DatabaseFailure('failed')),
    );
    expect(
      await repository.removeWatchlist(detail),
      Left(DatabaseFailure('failed')),
    );
  });
}
