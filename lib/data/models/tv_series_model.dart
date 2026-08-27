import 'package:ditonton/data/models/genre_model.dart';
import 'package:ditonton/data/models/tv_season_model.dart';
import 'package:ditonton/domain/entities/tv_series.dart';
import 'package:ditonton/domain/entities/tv_series_detail.dart';
import 'package:equatable/equatable.dart';

class TVSeriesModel extends Equatable {
  const TVSeriesModel({
    required this.id,
    required this.name,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.firstAirDate,
    required this.genreIds,
    required this.originalName,
    required this.popularity,
    required this.voteAverage,
    required this.voteCount,
  });

  factory TVSeriesModel.fromJson(Map<String, dynamic> json) => TVSeriesModel(
    id: json['id'] as int,
    name: json['name'] as String?,
    overview: json['overview'] as String?,
    posterPath: json['poster_path'] as String?,
    backdropPath: json['backdrop_path'] as String?,
    firstAirDate: json['first_air_date'] as String?,
    genreIds: (json['genre_ids'] as List<dynamic>?)?.cast<int>(),
    originalName: json['original_name'] as String?,
    popularity: (json['popularity'] as num?)?.toDouble(),
    voteAverage: (json['vote_average'] as num?)?.toDouble(),
    voteCount: json['vote_count'] as int?,
  );

  final int id;
  final String? name;
  final String? overview;
  final String? posterPath;
  final String? backdropPath;
  final String? firstAirDate;
  final List<int>? genreIds;
  final String? originalName;
  final double? popularity;
  final double? voteAverage;
  final int? voteCount;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'overview': overview,
    'poster_path': posterPath,
    'backdrop_path': backdropPath,
    'first_air_date': firstAirDate,
    'genre_ids': genreIds,
    'original_name': originalName,
    'popularity': popularity,
    'vote_average': voteAverage,
    'vote_count': voteCount,
  };

  TVSeries toEntity() => TVSeries(
    id: id,
    name: name,
    overview: overview,
    posterPath: posterPath,
    backdropPath: backdropPath,
    firstAirDate: firstAirDate,
    genreIds: genreIds,
    originalName: originalName,
    popularity: popularity,
    voteAverage: voteAverage,
    voteCount: voteCount,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    overview,
    posterPath,
    backdropPath,
    firstAirDate,
    genreIds,
    originalName,
    popularity,
    voteAverage,
    voteCount,
  ];
}

class TVSeriesResponse extends Equatable {
  const TVSeriesResponse({required this.results});

  factory TVSeriesResponse.fromJson(Map<String, dynamic> json) =>
      TVSeriesResponse(
        results: (json['results'] as List<dynamic>? ?? const [])
            .map((item) => TVSeriesModel.fromJson(item as Map<String, dynamic>))
            .toList(),
      );

  final List<TVSeriesModel> results;

  @override
  List<Object?> get props => [results];
}

class TVSeriesDetailResponse extends Equatable {
  const TVSeriesDetailResponse({
    required this.id,
    required this.name,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.firstAirDate,
    required this.genres,
    required this.numberOfEpisodes,
    required this.numberOfSeasons,
    required this.episodeRunTime,
    required this.seasons,
    required this.voteAverage,
    required this.voteCount,
  });

  factory TVSeriesDetailResponse.fromJson(Map<String, dynamic> json) =>
      TVSeriesDetailResponse(
        id: json['id'] as int,
        name: json['name'] as String? ?? '-',
        overview: json['overview'] as String? ?? '-',
        posterPath: json['poster_path'] as String?,
        backdropPath: json['backdrop_path'] as String?,
        firstAirDate: json['first_air_date'] as String? ?? '-',
        genres: (json['genres'] as List<dynamic>? ?? const [])
            .map((item) => GenreModel.fromJson(item as Map<String, dynamic>))
            .toList(),
        numberOfEpisodes: json['number_of_episodes'] as int? ?? 0,
        numberOfSeasons: json['number_of_seasons'] as int? ?? 0,
        episodeRunTime: (json['episode_run_time'] as List<dynamic>? ?? const [])
            .cast<int>(),
        seasons: (json['seasons'] as List<dynamic>? ?? const [])
            .map((item) => TVSeasonModel.fromJson(item as Map<String, dynamic>))
            .toList(),
        voteAverage: (json['vote_average'] as num? ?? 0).toDouble(),
        voteCount: json['vote_count'] as int? ?? 0,
      );

  final int id;
  final String name;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final String firstAirDate;
  final List<GenreModel> genres;
  final int numberOfEpisodes;
  final int numberOfSeasons;
  final List<int> episodeRunTime;
  final List<TVSeasonModel> seasons;
  final double voteAverage;
  final int voteCount;

  TVSeriesDetail toEntity() => TVSeriesDetail(
    id: id,
    name: name,
    overview: overview,
    posterPath: posterPath,
    backdropPath: backdropPath,
    firstAirDate: firstAirDate,
    genres: genres.map((genre) => genre.toEntity()).toList(),
    numberOfEpisodes: numberOfEpisodes,
    numberOfSeasons: numberOfSeasons,
    episodeRunTime: episodeRunTime,
    seasons: seasons.map((season) => season.toEntity()).toList(),
    voteAverage: voteAverage,
    voteCount: voteCount,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    overview,
    posterPath,
    backdropPath,
    firstAirDate,
    genres,
    numberOfEpisodes,
    numberOfSeasons,
    episodeRunTime,
    seasons,
    voteAverage,
    voteCount,
  ];
}

class TVSeriesTable extends Equatable {
  const TVSeriesTable({
    required this.id,
    required this.name,
    required this.overview,
    required this.posterPath,
  });

  factory TVSeriesTable.fromEntity(TVSeriesDetail tvSeries) => TVSeriesTable(
    id: tvSeries.id,
    name: tvSeries.name,
    overview: tvSeries.overview,
    posterPath: tvSeries.posterPath,
  );

  factory TVSeriesTable.fromMap(Map<String, dynamic> map) => TVSeriesTable(
    id: map['id'] as int,
    name: map['name'] as String,
    overview: map['overview'] as String,
    posterPath: map['posterPath'] as String?,
  );

  final int id;
  final String name;
  final String overview;
  final String? posterPath;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'overview': overview,
    'posterPath': posterPath,
  };

  TVSeries toEntity() => TVSeries.watchlist(
    id: id,
    name: name,
    overview: overview,
    posterPath: posterPath,
  );

  @override
  List<Object?> get props => [id, name, overview, posterPath];
}
