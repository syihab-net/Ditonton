import 'dart:convert';

import 'package:ditonton/common/exception.dart';
import 'package:ditonton/data/models/tv_season_model.dart';
import 'package:ditonton/data/models/tv_series_model.dart';
import 'package:http/http.dart' as http;

abstract class TVSeriesRemoteDataSource {
  Future<List<TVSeriesModel>> getOnAirTVSeries();
  Future<List<TVSeriesModel>> getPopularTVSeries();
  Future<List<TVSeriesModel>> getTopRatedTVSeries();
  Future<TVSeriesDetailResponse> getTVSeriesDetail(int id);
  Future<TVSeasonModel> getTVSeasonDetail(int tvSeriesId, int seasonNumber);
  Future<List<TVSeriesModel>> getTVSeriesRecommendations(int id);
  Future<List<TVSeriesModel>> searchTVSeries(String query);
}

class TVSeriesRemoteDataSourceImpl implements TVSeriesRemoteDataSource {
  TVSeriesRemoteDataSourceImpl({required this.client});

  static const _apiKey = '2174d146bb9c0eab47529b2e77d6b526';
  static const _baseUrl = 'https://api.themoviedb.org/3';
  final http.Client client;

  Uri _uri(String path, [Map<String, String> parameters = const {}]) =>
      Uri.parse(
        '$_baseUrl$path',
      ).replace(queryParameters: {'api_key': _apiKey, ...parameters});

  Future<Map<String, dynamic>> _get(Uri uri) async {
    final response = await client.get(uri);
    if (response.statusCode != 200) throw ServerException();
    return json.decode(response.body) as Map<String, dynamic>;
  }

  Future<List<TVSeriesModel>> _getList(Uri uri) async =>
      TVSeriesResponse.fromJson(await _get(uri)).results;

  @override
  Future<List<TVSeriesModel>> getOnAirTVSeries() =>
      _getList(_uri('/tv/on_the_air'));

  @override
  Future<List<TVSeriesModel>> getPopularTVSeries() =>
      _getList(_uri('/tv/popular'));

  @override
  Future<List<TVSeriesModel>> getTopRatedTVSeries() =>
      _getList(_uri('/tv/top_rated'));

  @override
  Future<TVSeriesDetailResponse> getTVSeriesDetail(int id) async =>
      TVSeriesDetailResponse.fromJson(await _get(_uri('/tv/$id')));

  @override
  Future<TVSeasonModel> getTVSeasonDetail(
    int tvSeriesId,
    int seasonNumber,
  ) async {
    final json = await _get(_uri('/tv/$tvSeriesId/season/$seasonNumber'));
    return TVSeasonModel.fromJson(json);
  }

  @override
  Future<List<TVSeriesModel>> getTVSeriesRecommendations(int id) =>
      _getList(_uri('/tv/$id/recommendations'));

  @override
  Future<List<TVSeriesModel>> searchTVSeries(String query) =>
      _getList(_uri('/search/tv', {'query': query}));
}
