import 'package:equatable/equatable.dart';

class TVSeries extends Equatable {
  const TVSeries({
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

  const TVSeries.watchlist({
    required this.id,
    required this.name,
    required this.overview,
    required this.posterPath,
  }) : backdropPath = null,
       firstAirDate = null,
       genreIds = null,
       originalName = null,
       popularity = null,
       voteAverage = null,
       voteCount = null;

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
