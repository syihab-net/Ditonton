import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/presentation/pages/tv_series_detail_page.dart';
import 'package:ditonton/presentation/provider/provider_states.dart';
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TV Series Watchlist')),
      body: BlocBuilder<WatchlistTVSeriesNotifier, TVSeriesCollectionState>(
        builder: (context, state) {
          if (state.status == RequestState.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == RequestState.error) {
            return Center(child: Text(state.message));
          }
          if (state.items.isEmpty) {
            return const Center(child: Text('Your TV watchlist is empty.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: state.items.length,
            itemBuilder: (_, index) {
              final tvSeries = state.items[index];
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
}
