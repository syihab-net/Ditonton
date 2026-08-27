import 'package:ditonton/common/constants.dart';
import 'package:ditonton/common/utils.dart';
import 'package:ditonton/injection.dart' as di;
import 'package:ditonton/presentation/pages/about_page.dart';
import 'package:ditonton/presentation/pages/home_movie_page.dart';
import 'package:ditonton/presentation/pages/home_tv_series_page.dart';
import 'package:ditonton/presentation/pages/movie_detail_page.dart';
import 'package:ditonton/presentation/pages/popular_movies_page.dart';
import 'package:ditonton/presentation/pages/search_page.dart';
import 'package:ditonton/presentation/pages/top_rated_movies_page.dart';
import 'package:ditonton/presentation/pages/tv_series_detail_page.dart';
import 'package:ditonton/presentation/pages/tv_series_list_page.dart';
import 'package:ditonton/presentation/pages/tv_series_search_page.dart';
import 'package:ditonton/presentation/pages/watchlist_movies_page.dart';
import 'package:ditonton/presentation/pages/watchlist_tv_series_page.dart';
import 'package:ditonton/presentation/provider/movie_detail_notifier.dart';
import 'package:ditonton/presentation/provider/movie_list_notifier.dart';
import 'package:ditonton/presentation/provider/movie_search_notifier.dart';
import 'package:ditonton/presentation/provider/popular_movies_notifier.dart';
import 'package:ditonton/presentation/provider/top_rated_movies_notifier.dart';
import 'package:ditonton/presentation/provider/tv_series_notifier.dart';
import 'package:ditonton/presentation/provider/watchlist_movie_notifier.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAnalytics.instance.logAppOpen();
  await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
  const crashlyticsTest = bool.fromEnvironment('CRASHLYTICS_TEST');
  if (kDebugMode && crashlyticsTest) {
    await FirebaseCrashlytics.instance.recordError(
      StateError('Ditonton Crashlytics verification'),
      StackTrace.current,
      reason: 'One-time project verification',
    );
  }
  di.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => di.locator<TVSeriesListNotifier>()),
        BlocProvider(create: (_) => di.locator<TVSeriesDetailNotifier>()),
        BlocProvider(create: (_) => di.locator<TVSeriesSearchNotifier>()),
        BlocProvider(create: (_) => di.locator<WatchlistTVSeriesNotifier>()),
        BlocProvider(create: (_) => di.locator<MovieListNotifier>()),
        BlocProvider(create: (_) => di.locator<MovieDetailNotifier>()),
        BlocProvider(create: (_) => di.locator<MovieSearchNotifier>()),
        BlocProvider(create: (_) => di.locator<TopRatedMoviesNotifier>()),
        BlocProvider(create: (_) => di.locator<PopularMoviesNotifier>()),
        BlocProvider(create: (_) => di.locator<WatchlistMovieNotifier>()),
      ],
      child: MaterialApp(
        title: 'Ditonton',
        theme: ThemeData.dark().copyWith(
          colorScheme: colorScheme,
          primaryColor: richBlack,
          scaffoldBackgroundColor: richBlack,
          textTheme: textTheme,
          drawerTheme: drawerTheme,
        ),
        home: HomeMoviePage(),
        navigatorObservers: [
          routeObserver,
          FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
        ],
        onGenerateRoute: (RouteSettings settings) {
          switch (settings.name) {
            case '/home':
              return MaterialPageRoute(builder: (_) => HomeMoviePage());
            case HomeTVSeriesPage.routeName:
              return MaterialPageRoute(
                builder: (_) => const HomeTVSeriesPage(),
              );
            case TVSeriesListPage.onAirRoute:
              return CupertinoPageRoute(
                builder: (_) =>
                    const TVSeriesListPage(category: TVSeriesCategory.onAir),
              );
            case TVSeriesListPage.popularRoute:
              return CupertinoPageRoute(
                builder: (_) =>
                    const TVSeriesListPage(category: TVSeriesCategory.popular),
              );
            case TVSeriesListPage.topRatedRoute:
              return CupertinoPageRoute(
                builder: (_) =>
                    const TVSeriesListPage(category: TVSeriesCategory.topRated),
              );
            case TVSeriesDetailPage.routeName:
              final id = settings.arguments as int;
              return MaterialPageRoute(
                builder: (_) => TVSeriesDetailPage(id: id),
                settings: settings,
              );
            case TVSeriesSearchPage.routeName:
              return CupertinoPageRoute(
                builder: (_) => const TVSeriesSearchPage(),
              );
            case WatchlistTVSeriesPage.routeName:
              return MaterialPageRoute(
                builder: (_) => const WatchlistTVSeriesPage(),
              );
            case PopularMoviesPage.routeName:
              return CupertinoPageRoute(builder: (_) => PopularMoviesPage());
            case TopRatedMoviesPage.routeName:
              return CupertinoPageRoute(builder: (_) => TopRatedMoviesPage());
            case MovieDetailPage.routeName:
              final id = settings.arguments as int;
              return MaterialPageRoute(
                builder: (_) => MovieDetailPage(id: id),
                settings: settings,
              );
            case SearchPage.routeName:
              return CupertinoPageRoute(builder: (_) => SearchPage());
            case WatchlistMoviesPage.routeName:
              return MaterialPageRoute(builder: (_) => WatchlistMoviesPage());
            case AboutPage.routeName:
              return MaterialPageRoute(builder: (_) => AboutPage());
            default:
              return MaterialPageRoute(
                builder: (_) {
                  return Scaffold(
                    body: Center(child: Text('Page not found :(')),
                  );
                },
              );
          }
        },
      ),
    );
  }
}
