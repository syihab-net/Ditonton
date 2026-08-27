import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/presentation/pages/tv_series_detail_page.dart';
import 'package:ditonton/presentation/provider/tv_series_notifier.dart';
import 'package:ditonton/presentation/widgets/tv_series_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WatchlistTVSeriesPage extends StatefulWidget {
  const WatchlistTVSeriesPage({super.key});
  static const routeName = '/tv/watchlist';

  @override
  State<WatchlistTVSeriesPage> createState() => _WatchlistTVSeriesPageState();
}

class _WatchlistTVSeriesPageState extends State<WatchlistTVSeriesPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      context.read<WatchlistTVSeriesNotifier>().fetchWatchlistTVSeries,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('TV Series Watchlist')),
    body: BlocBuilder<WatchlistTVSeriesNotifier, int>(
      builder: (context, _) {
        final data = context.read<WatchlistTVSeriesNotifier>();
        if (data.requestState == RequestState.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (data.requestState == RequestState.error) {
          return Center(child: Text(data.message));
        }
        if (data.watchlist.isEmpty) {
          return const Center(child: Text('Your TV watchlist is empty.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: data.watchlist.length,
          itemBuilder: (_, index) {
            final tvSeries = data.watchlist[index];
            return TVSeriesCard(
              tvSeries,
              onTap: () async {
                await Navigator.pushNamed(
                  context,
                  TVSeriesDetailPage.routeName,
                  arguments: tvSeries.id,
                );
                if (!context.mounted) return;
                await context
                    .read<WatchlistTVSeriesNotifier>()
                    .fetchWatchlistTVSeries();
              },
            );
          },
        );
      },
    ),
  );
}
