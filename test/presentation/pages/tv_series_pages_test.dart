import 'package:dartz/dartz.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/domain/entities/genre.dart';
import 'package:ditonton/domain/entities/tv_season.dart';
import 'package:ditonton/domain/entities/tv_series.dart';
import 'package:ditonton/domain/entities/tv_series_detail.dart';
import 'package:ditonton/domain/repositories/tv_series_repository.dart';
import 'package:ditonton/domain/usecases/tv_series_usecases.dart';
import 'package:ditonton/presentation/pages/home_tv_series_page.dart';
import 'package:ditonton/presentation/pages/tv_series_detail_page.dart';
import 'package:ditonton/presentation/pages/tv_series_list_page.dart';
import 'package:ditonton/presentation/pages/tv_series_search_page.dart';
import 'package:ditonton/presentation/pages/watchlist_tv_series_page.dart';
import 'package:ditonton/presentation/provider/tv_series_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

const uiItem = TVSeries(
  id: 1,
  name: 'A Series',
  overview: 'A useful synopsis.',
  posterPath: null,
  backdropPath: null,
  firstAirDate: '2024-01-01',
  genreIds: [18],
  originalName: 'A Series',
  popularity: 1,
  voteAverage: 8,
  voteCount: 10,
);

final uiDetail = TVSeriesDetail(
  id: 1,
  name: 'A Series',
  overview: 'A useful synopsis.',
  posterPath: null,
  backdropPath: null,
  firstAirDate: '2024-01-01',
  genres: [Genre(id: 18, name: 'Drama')],
  numberOfEpisodes: 8,
  numberOfSeasons: 1,
  episodeRunTime: const [45],
  seasons: const [
    TVSeason(
      id: 10,
      name: 'Season 1',
      overview: '',
      posterPath: null,
      airDate: null,
      episodeCount: 1,
      seasonNumber: 1,
    ),
  ],
  voteAverage: 8,
  voteCount: 10,
);

class UiRepository implements TVSeriesRepository {
  bool added = false;
  List<TVSeries> watchlist = [uiItem];
  @override
  Future<Either<Failure, List<TVSeries>>> getOnAirTVSeries() async =>
      const Right([uiItem]);
  @override
  Future<Either<Failure, List<TVSeries>>> getPopularTVSeries() async =>
      const Right([uiItem]);
  @override
  Future<Either<Failure, List<TVSeries>>> getTopRatedTVSeries() async =>
      const Right([uiItem]);
  @override
  Future<Either<Failure, TVSeriesDetail>> getTVSeriesDetail(int id) async =>
      Right(uiDetail);
  @override
  Future<Either<Failure, TVSeason>> getTVSeasonDetail(
    int tvSeriesId,
    int seasonNumber,
  ) async => const Right(
    TVSeason(
      id: 10,
      name: 'Season 1',
      overview: '',
      posterPath: null,
      airDate: null,
      episodeCount: 1,
      seasonNumber: 1,
      episodes: [
        TVEpisode(
          id: 11,
          name: 'Pilot',
          overview: 'Episode overview',
          stillPath: null,
          airDate: null,
          episodeNumber: 1,
          seasonNumber: 1,
          runtime: 45,
          voteAverage: 8,
        ),
      ],
    ),
  );
  @override
  Future<Either<Failure, List<TVSeries>>> getTVSeriesRecommendations(
    int id,
  ) async => const Right([uiItem]);
  @override
  Future<Either<Failure, List<TVSeries>>> searchTVSeries(String query) async =>
      const Right([uiItem]);
  @override
  Future<Either<Failure, List<TVSeries>>> getWatchlistTVSeries() async =>
      Right(watchlist);
  @override
  Future<bool> isAddedToWatchlist(int id) async => added;
  @override
  Future<Either<Failure, String>> saveWatchlist(TVSeriesDetail tvSeries) async {
    added = true;
    watchlist = [uiItem];
    return const Right('Added to Watchlist');
  }

  @override
  Future<Either<Failure, String>> removeWatchlist(
    TVSeriesDetail tvSeries,
  ) async {
    added = false;
    watchlist = [];
    return const Right('Removed from Watchlist');
  }
}

Widget testApp(Widget home, {UiRepository? repository}) {
  final dataSource = repository ?? UiRepository();
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => TVSeriesListNotifier(
          getOnAirTVSeries: GetOnAirTVSeries(dataSource),
          getPopularTVSeries: GetPopularTVSeries(dataSource),
          getTopRatedTVSeries: GetTopRatedTVSeries(dataSource),
        ),
      ),
      ChangeNotifierProvider(
        create: (_) => TVSeriesDetailNotifier(
          getDetail: GetTVSeriesDetail(dataSource),
          getRecommendations: GetTVSeriesRecommendations(dataSource),
          getSeasonDetail: GetTVSeasonDetail(dataSource),
          getWatchlistStatus: GetTVSeriesWatchlistStatus(dataSource),
          saveWatchlist: SaveTVSeriesWatchlist(dataSource),
          removeWatchlist: RemoveTVSeriesWatchlist(dataSource),
        ),
      ),
      ChangeNotifierProvider(
        create: (_) => TVSeriesSearchNotifier(SearchTVSeries(dataSource)),
      ),
      ChangeNotifierProvider(
        create: (_) =>
            WatchlistTVSeriesNotifier(GetWatchlistTVSeries(dataSource)),
      ),
    ],
    child: MaterialApp(
      home: home,
      onGenerateRoute: (settings) {
        if (settings.name == TVSeriesDetailPage.routeName) {
          return MaterialPageRoute<void>(
            builder: (_) => TVSeriesDetailPage(id: settings.arguments! as int),
          );
        }
        return null;
      },
    ),
  );
}

void main() {
  testWidgets('home shows all required TV Series sections', (tester) async {
    await tester.pumpWidget(testApp(const HomeTVSeriesPage()));
    await tester.pump();

    expect(find.text('On The Air'), findsOneWidget);
    expect(find.text('Popular'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pump();
    expect(find.text('Top Rated'), findsOneWidget);
    expect(find.text('A Series'), findsWidgets);
  });

  testWidgets('full list page displays TV cards', (tester) async {
    await tester.pumpWidget(
      testApp(const TVSeriesListPage(category: TVSeriesCategory.popular)),
    );
    await tester.pump();

    expect(find.text('Popular TV Series'), findsOneWidget);
    expect(find.text('A Series'), findsWidgets);
  });

  testWidgets('search page searches through its notifier', (tester) async {
    await tester.pumpWidget(testApp(const TVSeriesSearchPage()));
    await tester.enterText(find.byType(TextField), 'A Series');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();

    expect(find.text('A Series'), findsWidgets);
  });

  testWidgets(
    'detail shows title, rating, synopsis, seasons, and recommendations',
    (tester) async {
      await tester.pumpWidget(testApp(const TVSeriesDetailPage(id: 1)));
      await tester.pump();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -420));
      await tester.pump();

      expect(find.text('A Series'), findsWidgets);
      expect(find.text('Synopsis'), findsOneWidget);
      expect(find.text('1 seasons'), findsOneWidget);
      expect(find.text('8 episodes'), findsOneWidget);
      expect(find.text('Recommendations'), findsOneWidget);
      expect(find.text('Season 1'), findsOneWidget);
      expect(find.text('1. Pilot'), findsOneWidget);
      expect(find.text('Watchlist'), findsOneWidget);
    },
  );

  testWidgets('watchlist page displays persisted TV items', (tester) async {
    await tester.pumpWidget(testApp(const WatchlistTVSeriesPage()));
    await tester.pump();

    expect(find.text('TV Series Watchlist'), findsOneWidget);
    expect(find.text('A Series'), findsOneWidget);
  });

  testWidgets('watchlist refreshes immediately after an item is removed', (
    tester,
  ) async {
    final repository = UiRepository()..added = true;
    await tester.pumpWidget(
      testApp(const WatchlistTVSeriesPage(), repository: repository),
    );
    await tester.pump();

    await tester.tap(find.text('A Series'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -350));
    await tester.pump();
    await tester.tap(find.text('Watchlist'));
    await tester.pump();
    Navigator.of(tester.element(find.byType(TVSeriesDetailPage))).pop();
    await tester.pump();

    expect(find.text('Your TV watchlist is empty.'), findsOneWidget);
  });
}
