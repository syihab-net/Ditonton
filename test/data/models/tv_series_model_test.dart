import 'package:ditonton/data/models/tv_season_model.dart';
import 'package:ditonton/data/models/tv_series_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const listJson = {
    'id': 1399,
    'name': 'Game of Thrones',
    'overview': 'Nine noble families fight for control.',
    'poster_path': '/poster.jpg',
    'backdrop_path': '/backdrop.jpg',
    'first_air_date': '2011-04-17',
    'genre_ids': [18, 10765],
    'original_name': 'Game of Thrones',
    'popularity': 369.594,
    'vote_average': 8.4,
    'vote_count': 24114,
  };

  test('parses TV list JSON and maps it to an entity', () {
    final model = TVSeriesModel.fromJson(listJson);

    expect(model.id, 1399);
    expect(model.name, 'Game of Thrones');
    expect(model.genreIds, [18, 10765]);
    expect(model.toEntity().voteAverage, 8.4);
    expect(model.toJson()['first_air_date'], '2011-04-17');
  });

  test('parses a response containing TV results', () {
    final response = TVSeriesResponse.fromJson({
      'page': 1,
      'results': [listJson],
    });

    expect(response.results, hasLength(1));
    expect(response.results.first.id, 1399);
  });

  test('parses TV detail JSON including season and episode information', () {
    final model = TVSeriesDetailResponse.fromJson({
      ...listJson,
      'genres': [
        {'id': 18, 'name': 'Drama'},
      ],
      'number_of_episodes': 73,
      'number_of_seasons': 8,
      'episode_run_time': [60],
    });
    final entity = model.toEntity();

    expect(entity.name, 'Game of Thrones');
    expect(entity.genres.first.name, 'Drama');
    expect(entity.numberOfSeasons, 8);
    expect(entity.numberOfEpisodes, 73);
    expect(entity.episodeRunTime, [60]);
  });

  test('maps detail to a persistent table and back to watchlist entity', () {
    final detail = TVSeriesDetailResponse.fromJson({
      ...listJson,
      'genres': const [],
      'number_of_episodes': 73,
      'number_of_seasons': 8,
      'episode_run_time': [60],
    }).toEntity();
    final table = TVSeriesTable.fromEntity(detail);
    final restored = TVSeriesTable.fromMap(table.toJson()).toEntity();

    expect(table.name, detail.name);
    expect(restored.id, detail.id);
    expect(restored.name, detail.name);
    expect(restored.overview, detail.overview);
  });

  test('parses complete season details and episode list', () {
    final season = TVSeasonModel.fromJson({
      'id': 100,
      'name': 'Season 1',
      'overview': 'Season overview',
      'poster_path': '/season.jpg',
      'air_date': '2024-01-01',
      'episode_count': 1,
      'season_number': 1,
      'episodes': [
        {
          'id': 101,
          'name': 'Pilot',
          'overview': 'Episode overview',
          'still_path': '/episode.jpg',
          'air_date': '2024-01-01',
          'episode_number': 1,
          'season_number': 1,
          'runtime': 45,
          'vote_average': 8.5,
        },
      ],
    }).toEntity();

    expect(season.seasonNumber, 1);
    expect(season.episodes, hasLength(1));
    expect(season.episodes.first.name, 'Pilot');
    expect(season.episodes.first.runtime, 45);
  });
}
