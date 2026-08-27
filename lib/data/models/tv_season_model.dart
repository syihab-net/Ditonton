import 'package:ditonton/domain/entities/tv_season.dart';
import 'package:equatable/equatable.dart';

class TVSeasonModel extends Equatable {
  const TVSeasonModel({
    required this.id,
    required this.name,
    required this.overview,
    required this.posterPath,
    required this.airDate,
    required this.episodeCount,
    required this.seasonNumber,
    this.episodes = const [],
  });

  factory TVSeasonModel.fromJson(Map<String, dynamic> json) {
    return TVSeasonModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '-',
      overview: json['overview'] as String? ?? '',
      posterPath: json['poster_path'] as String?,
      airDate: json['air_date'] as String?,
      episodeCount: json['episode_count'] as int? ?? 0,
      seasonNumber: json['season_number'] as int? ?? 0,
      episodes: (json['episodes'] as List<dynamic>? ?? const [])
          .map((item) => TVEpisodeModel.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final int id;
  final String name;
  final String overview;
  final String? posterPath;
  final String? airDate;
  final int episodeCount;
  final int seasonNumber;
  final List<TVEpisodeModel> episodes;

  TVSeason toEntity() {
    return TVSeason(
      id: id,
      name: name,
      overview: overview,
      posterPath: posterPath,
      airDate: airDate,
      episodeCount: episodeCount,
      seasonNumber: seasonNumber,
      episodes: episodes.map((episode) => episode.toEntity()).toList(),
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    overview,
    posterPath,
    airDate,
    episodeCount,
    seasonNumber,
    episodes,
  ];
}

class TVEpisodeModel extends Equatable {
  const TVEpisodeModel({
    required this.id,
    required this.name,
    required this.overview,
    required this.stillPath,
    required this.airDate,
    required this.episodeNumber,
    required this.seasonNumber,
    required this.runtime,
    required this.voteAverage,
  });

  factory TVEpisodeModel.fromJson(Map<String, dynamic> json) {
    return TVEpisodeModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '-',
      overview: json['overview'] as String? ?? '',
      stillPath: json['still_path'] as String?,
      airDate: json['air_date'] as String?,
      episodeNumber: json['episode_number'] as int? ?? 0,
      seasonNumber: json['season_number'] as int? ?? 0,
      runtime: json['runtime'] as int?,
      voteAverage: (json['vote_average'] as num? ?? 0).toDouble(),
    );
  }

  final int id;
  final String name;
  final String overview;
  final String? stillPath;
  final String? airDate;
  final int episodeNumber;
  final int seasonNumber;
  final int? runtime;
  final double voteAverage;

  TVEpisode toEntity() {
    return TVEpisode(
      id: id,
      name: name,
      overview: overview,
      stillPath: stillPath,
      airDate: airDate,
      episodeNumber: episodeNumber,
      seasonNumber: seasonNumber,
      runtime: runtime,
      voteAverage: voteAverage,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    overview,
    stillPath,
    airDate,
    episodeNumber,
    seasonNumber,
    runtime,
    voteAverage,
  ];
}
