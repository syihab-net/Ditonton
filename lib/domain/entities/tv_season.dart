import 'package:equatable/equatable.dart';

class TVSeason extends Equatable {
  const TVSeason({
    required this.id,
    required this.name,
    required this.overview,
    required this.posterPath,
    required this.airDate,
    required this.episodeCount,
    required this.seasonNumber,
    this.episodes = const [],
  });

  final int id;
  final String name;
  final String overview;
  final String? posterPath;
  final String? airDate;
  final int episodeCount;
  final int seasonNumber;
  final List<TVEpisode> episodes;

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

class TVEpisode extends Equatable {
  const TVEpisode({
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

  final int id;
  final String name;
  final String overview;
  final String? stillPath;
  final String? airDate;
  final int episodeNumber;
  final int seasonNumber;
  final int? runtime;
  final double voteAverage;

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
