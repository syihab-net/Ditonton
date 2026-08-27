import 'dart:convert';

import 'package:ditonton/common/exception.dart';
import 'package:ditonton/data/datasources/tv_series_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const tvJson = {
    'id': 1399,
    'name': 'Game of Thrones',
    'overview': 'Overview',
    'poster_path': '/poster.jpg',
    'backdrop_path': '/backdrop.jpg',
    'first_air_date': '2011-04-17',
    'genre_ids': [18],
    'original_name': 'Game of Thrones',
    'popularity': 10.0,
    'vote_average': 8.4,
    'vote_count': 100,
  };

  test(
    'requests on-air, popular, top-rated, recommendation, and search endpoints',
    () async {
      final requestedPaths = <String>[];
      final client = MockClient((request) async {
        requestedPaths.add(request.url.path);
        if (request.url.path == '/3/search/tv') {
          expect(request.url.queryParameters['query'], 'Game of Thrones');
        }
        return http.Response(
          jsonEncode({
            'results': [tvJson],
          }),
          200,
        );
      });
      final source = TVSeriesRemoteDataSourceImpl(client: client);

      expect(await source.getOnAirTVSeries(), hasLength(1));
      expect(await source.getPopularTVSeries(), hasLength(1));
      expect(await source.getTopRatedTVSeries(), hasLength(1));
      expect(await source.getTVSeriesRecommendations(1399), hasLength(1));
      expect(await source.searchTVSeries('Game of Thrones'), hasLength(1));
      expect(requestedPaths, [
        '/3/tv/on_the_air',
        '/3/tv/popular',
        '/3/tv/top_rated',
        '/3/tv/1399/recommendations',
        '/3/search/tv',
      ]);
    },
  );

  test('requests TV detail endpoint and parses its response', () async {
    final client = MockClient(
      (request) async => http.Response(
        jsonEncode({
          ...tvJson,
          'genres': [
            {'id': 18, 'name': 'Drama'},
          ],
          'number_of_episodes': 73,
          'number_of_seasons': 8,
          'episode_run_time': [60],
        }),
        200,
      ),
    );
    final detail = await TVSeriesRemoteDataSourceImpl(
      client: client,
    ).getTVSeriesDetail(1399);

    expect(detail.id, 1399);
    expect(detail.numberOfSeasons, 8);
  });

  test('requests season details endpoint and parses all episodes', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/3/tv/1399/season/1');
      return http.Response(
        jsonEncode({
          'id': 100,
          'name': 'Season 1',
          'overview': 'Season overview',
          'poster_path': '/season.jpg',
          'air_date': '2011-04-17',
          'season_number': 1,
          'episodes': [
            {
              'id': 101,
              'name': 'Winter Is Coming',
              'overview': 'Episode overview',
              'still_path': '/episode.jpg',
              'air_date': '2011-04-17',
              'episode_number': 1,
              'season_number': 1,
              'runtime': 62,
              'vote_average': 8.5,
            },
          ],
        }),
        200,
      );
    });

    final season = await TVSeriesRemoteDataSourceImpl(
      client: client,
    ).getTVSeasonDetail(1399, 1);

    expect(season.episodes, hasLength(1));
    expect(season.episodes.first.name, 'Winter Is Coming');
  });

  test('throws ServerException for a non-200 response', () async {
    final source = TVSeriesRemoteDataSourceImpl(
      client: MockClient((_) async => http.Response('Not found', 404)),
    );

    expect(source.getPopularTVSeries(), throwsA(isA<ServerException>()));
  });
}
