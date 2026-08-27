import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:ditonton/common/exception.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/data/datasources/tv_series_local_data_source.dart';
import 'package:ditonton/data/datasources/tv_series_remote_data_source.dart';
import 'package:ditonton/data/models/tv_series_model.dart';
import 'package:ditonton/domain/entities/tv_season.dart';
import 'package:ditonton/domain/entities/tv_series.dart';
import 'package:ditonton/domain/entities/tv_series_detail.dart';
import 'package:ditonton/domain/repositories/tv_series_repository.dart';

class TVSeriesRepositoryImpl implements TVSeriesRepository {
  TVSeriesRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  final TVSeriesRemoteDataSource remoteDataSource;
  final TVSeriesLocalDataSource localDataSource;

  Future<Either<Failure, List<TVSeries>>> _remoteList(
    Future<List<TVSeriesModel>> Function() request,
  ) async {
    try {
      final result = await request();
      return Right(result.map((model) => model.toEntity()).toList());
    } on ServerException {
      return Left(ServerFailure(''));
    } on SocketException {
      return Left(ConnectionFailure('Failed to connect to the network'));
    }
  }

  @override
  Future<Either<Failure, List<TVSeries>>> getOnAirTVSeries() =>
      _remoteList(remoteDataSource.getOnAirTVSeries);

  @override
  Future<Either<Failure, List<TVSeries>>> getPopularTVSeries() =>
      _remoteList(remoteDataSource.getPopularTVSeries);

  @override
  Future<Either<Failure, List<TVSeries>>> getTopRatedTVSeries() =>
      _remoteList(remoteDataSource.getTopRatedTVSeries);

  @override
  Future<Either<Failure, TVSeriesDetail>> getTVSeriesDetail(int id) async {
    try {
      return Right((await remoteDataSource.getTVSeriesDetail(id)).toEntity());
    } on ServerException {
      return Left(ServerFailure(''));
    } on SocketException {
      return Left(ConnectionFailure('Failed to connect to the network'));
    }
  }

  @override
  Future<Either<Failure, TVSeason>> getTVSeasonDetail(
    int tvSeriesId,
    int seasonNumber,
  ) async {
    try {
      final result = await remoteDataSource.getTVSeasonDetail(
        tvSeriesId,
        seasonNumber,
      );
      return Right(result.toEntity());
    } on ServerException {
      return Left(ServerFailure(''));
    } on SocketException {
      return Left(ConnectionFailure('Failed to connect to the network'));
    }
  }

  @override
  Future<Either<Failure, List<TVSeries>>> getTVSeriesRecommendations(int id) =>
      _remoteList(() => remoteDataSource.getTVSeriesRecommendations(id));

  @override
  Future<Either<Failure, List<TVSeries>>> searchTVSeries(String query) =>
      _remoteList(() => remoteDataSource.searchTVSeries(query));

  @override
  Future<Either<Failure, String>> saveWatchlist(TVSeriesDetail tvSeries) async {
    try {
      return Right(
        await localDataSource.insertWatchlist(
          TVSeriesTable.fromEntity(tvSeries),
        ),
      );
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, String>> removeWatchlist(
    TVSeriesDetail tvSeries,
  ) async {
    try {
      return Right(
        await localDataSource.removeWatchlist(
          TVSeriesTable.fromEntity(tvSeries),
        ),
      );
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<bool> isAddedToWatchlist(int id) async =>
      await localDataSource.getTVSeriesById(id) != null;

  @override
  Future<Either<Failure, List<TVSeries>>> getWatchlistTVSeries() async {
    final result = await localDataSource.getWatchlistTVSeries();
    return Right(result.map((item) => item.toEntity()).toList());
  }
}
