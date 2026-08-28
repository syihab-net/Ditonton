import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/tv_series.dart';
import 'package:ditonton/presentation/provider/provider_states.dart';
import 'package:ditonton/presentation/provider/tv_series_notifier.dart';
import 'package:ditonton/presentation/widgets/tv_series_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum TVSeriesCategory { onAir, popular, topRated }

class TVSeriesListPage extends StatefulWidget {
  const TVSeriesListPage({super.key, required this.category});

  static const onAirRoute = '/tv/on-air';
  static const popularRoute = '/tv/popular';
  static const topRatedRoute = '/tv/top-rated';
  final TVSeriesCategory category;

  @override
  State<TVSeriesListPage> createState() => _TVSeriesListPageState();
}

class _TVSeriesListPageState extends State<TVSeriesListPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_fetch);
  }

  Future<void> _fetch() {
    final notifier = context.read<TVSeriesListNotifier>();
    return switch (widget.category) {
      TVSeriesCategory.onAir => notifier.fetchOnAirTVSeries(),
      TVSeriesCategory.popular => notifier.fetchPopularTVSeries(),
      TVSeriesCategory.topRated => notifier.fetchTopRatedTVSeries(),
    };
  }

  String get _title => switch (widget.category) {
    TVSeriesCategory.onAir => 'On The Air TV Series',
    TVSeriesCategory.popular => 'Popular TV Series',
    TVSeriesCategory.topRated => 'Top Rated TV Series',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      body: BlocBuilder<TVSeriesListNotifier, TVSeriesListState>(
        builder: (_, state) {
          final (requestState, items) = switch (widget.category) {
            TVSeriesCategory.onAir => (state.onAirState, state.onAir),
            TVSeriesCategory.popular => (state.popularState, state.popular),
            TVSeriesCategory.topRated => (state.topRatedState, state.topRated),
          };
          return _buildContent(requestState, items, state.message);
        },
      ),
    );
  }

  Widget _buildContent(
    RequestState state,
    List<TVSeries> items,
    String message,
  ) {
    if (state == RequestState.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state == RequestState.error) return Center(child: Text(message));
    return RefreshIndicator(
      onRefresh: _fetch,
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: items.length,
        itemBuilder: (_, index) => TVSeriesCard(items[index]),
      ),
    );
  }
}
