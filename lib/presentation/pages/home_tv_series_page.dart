import 'package:ditonton/common/constants.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/tv_series.dart';
import 'package:ditonton/presentation/pages/about_page.dart';
import 'package:ditonton/presentation/pages/tv_series_list_page.dart';
import 'package:ditonton/presentation/pages/tv_series_search_page.dart';
import 'package:ditonton/presentation/pages/watchlist_movies_page.dart';
import 'package:ditonton/presentation/pages/watchlist_tv_series_page.dart';
import 'package:ditonton/presentation/provider/provider_states.dart';
import 'package:ditonton/presentation/provider/tv_series_notifier.dart';
import 'package:ditonton/presentation/widgets/tv_series_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeTVSeriesPage extends StatefulWidget {
  const HomeTVSeriesPage({super.key});
  static const routeName = '/tv';

  @override
  State<HomeTVSeriesPage> createState() => _HomeTVSeriesPageState();
}

class _HomeTVSeriesPageState extends State<HomeTVSeriesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _refresh();
    });
  }

  Future<void> _refresh() async {
    final notifier = context.read<TVSeriesListNotifier>();
    await Future.wait([
      notifier.fetchOnAirTVSeries(),
      notifier.fetchPopularTVSeries(),
      notifier.fetchTopRatedTVSeries(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const _TVDrawer(),
      appBar: AppBar(
        title: const Text('Ditonton • TV Series'),
        actions: [
          IconButton(
            tooltip: 'Search TV Series',
            onPressed: () {
              Navigator.pushNamed(context, TVSeriesSearchPage.routeName);
            },
            icon: const Icon(Icons.search),
          ),
        ],
      ),
      body: BlocBuilder<TVSeriesListNotifier, TVSeriesListState>(
        builder: (_, state) {
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _TvSection(
                  title: 'On The Air',
                  state: state.onAirState,
                  items: state.onAir,
                  message: state.message,
                  onMore: () {
                    Navigator.pushNamed(context, TVSeriesListPage.onAirRoute);
                  },
                ),
                _TvSection(
                  title: 'Popular',
                  state: state.popularState,
                  items: state.popular,
                  message: state.message,
                  onMore: () {
                    Navigator.pushNamed(context, TVSeriesListPage.popularRoute);
                  },
                ),
                _TvSection(
                  title: 'Top Rated',
                  state: state.topRatedState,
                  items: state.topRated,
                  message: state.message,
                  onMore: () {
                    Navigator.pushNamed(
                      context,
                      TVSeriesListPage.topRatedRoute,
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TvSection extends StatelessWidget {
  const _TvSection({
    required this.title,
    required this.state,
    required this.items,
    required this.message,
    required this.onMore,
  });

  final String title;
  final RequestState state;
  final List<TVSeries> items;
  final String message;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: heading6),
          TextButton.icon(
            onPressed: onMore,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.chevron_right),
            label: const Text('See More'),
          ),
        ],
      ),
      SizedBox(
        height: 210,
        child: switch (state) {
          RequestState.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          RequestState.error => Center(child: Text(message)),
          RequestState.loaded => ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, index) {
              return TVSeriesCard(items[index], horizontal: true);
            },
          ),
          _ => const SizedBox.shrink(),
        },
      ),
      const SizedBox(height: 12),
    ],
  );
}

class _TVDrawer extends StatelessWidget {
  const _TVDrawer();

  @override
  Widget build(BuildContext context) => Drawer(
    child: ListView(
      children: [
        UserAccountsDrawerHeader(
          currentAccountPicture: CircleAvatar(
            backgroundImage: const AssetImage('assets/circle-g.png'),
            backgroundColor: Colors.grey.shade900,
          ),
          accountName: const Text('Ditonton'),
          accountEmail: const Text('Movie & TV Series Catalogue'),
        ),
        ListTile(
          leading: const Icon(Icons.movie),
          title: const Text('Movies'),
          onTap: () => Navigator.pushReplacementNamed(context, '/home'),
        ),
        ListTile(
          leading: const Icon(Icons.tv),
          title: const Text('TV Series'),
          selected: true,
          onTap: () => Navigator.pop(context),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.save_alt),
          title: const Text('Movie Watchlist'),
          onTap: () {
            Navigator.pushNamed(context, WatchlistMoviesPage.routeName);
          },
        ),
        ListTile(
          leading: const Icon(Icons.playlist_add_check),
          title: const Text('TV Watchlist'),
          onTap: () {
            Navigator.pushNamed(context, WatchlistTVSeriesPage.routeName);
          },
        ),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('About'),
          onTap: () => Navigator.pushNamed(context, AboutPage.routeName),
        ),
      ],
    ),
  );
}
