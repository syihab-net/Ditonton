import 'package:dartz/dartz.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/domain/entities/tv_season.dart';
import 'package:ditonton/domain/entities/tv_series.dart';
import 'package:ditonton/domain/entities/tv_series_detail.dart';
import 'package:ditonton/domain/repositories/tv_series_repository.dart';

class GetOnAirTVSeries {
  GetOnAirTVSeries(this.repository);
  final TVSeriesRepository repository;
  Future<Either<Failure, List<TVSeries>>> execute() =>
      repository.getOnAirTVSeries();
}

class GetPopularTVSeries {
  GetPopularTVSeries(this.repository);
  final TVSeriesRepository repository;
  Future<Either<Failure, List<TVSeries>>> execute() =>
      repository.getPopularTVSeries();
}

class GetTopRatedTVSeries {
  GetTopRatedTVSeries(this.repository);
  final TVSeriesRepository repository;
  Future<Either<Failure, List<TVSeries>>> execute() =>
      repository.getTopRatedTVSeries();
}

class GetTVSeriesDetail {
  GetTVSeriesDetail(this.repository);
  final TVSeriesRepository repository;
  Future<Either<Failure, TVSeriesDetail>> execute(int id) =>
      repository.getTVSeriesDetail(id);
}

class GetTVSeasonDetail {
  GetTVSeasonDetail(this.repository);

  final TVSeriesRepository repository;

  Future<Either<Failure, TVSeason>> execute(int tvSeriesId, int seasonNumber) {
    return repository.getTVSeasonDetail(tvSeriesId, seasonNumber);
  }
}

class GetTVSeriesRecommendations {
  GetTVSeriesRecommendations(this.repository);
  final TVSeriesRepository repository;
  Future<Either<Failure, List<TVSeries>>> execute(int id) =>
      repository.getTVSeriesRecommendations(id);
}

class SearchTVSeries {
  SearchTVSeries(this.repository);
  final TVSeriesRepository repository;
  Future<Either<Failure, List<TVSeries>>> execute(String query) =>
      repository.searchTVSeries(query);
}

class SaveTVSeriesWatchlist {
  SaveTVSeriesWatchlist(this.repository);
  final TVSeriesRepository repository;
  Future<Either<Failure, String>> execute(TVSeriesDetail tvSeries) =>
      repository.saveWatchlist(tvSeries);
}

class RemoveTVSeriesWatchlist {
  RemoveTVSeriesWatchlist(this.repository);
  final TVSeriesRepository repository;
  Future<Either<Failure, String>> execute(TVSeriesDetail tvSeries) =>
      repository.removeWatchlist(tvSeries);
}

class GetTVSeriesWatchlistStatus {
  GetTVSeriesWatchlistStatus(this.repository);
  final TVSeriesRepository repository;
  Future<bool> execute(int id) => repository.isAddedToWatchlist(id);
}

class GetWatchlistTVSeries {
  GetWatchlistTVSeries(this.repository);
  final TVSeriesRepository repository;
  Future<Either<Failure, List<TVSeries>>> execute() =>
      repository.getWatchlistTVSeries();
}
