import 'package:ditonton/domain/entities/genre.dart';
import 'package:ditonton/domain/entities/tv_season.dart';
import 'package:equatable/equatable.dart';

class TVSeriesDetail extends Equatable {
  const TVSeriesDetail({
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

  final int id;
  final String name;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final String firstAirDate;
  final List<Genre> genres;
  final int numberOfEpisodes;
  final int numberOfSeasons;
  final List<int> episodeRunTime;
  final List<TVSeason> seasons;
  final double voteAverage;
  final int voteCount;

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
