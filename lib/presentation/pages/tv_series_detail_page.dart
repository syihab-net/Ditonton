import 'package:cached_network_image/cached_network_image.dart';
import 'package:ditonton/common/constants.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/tv_season.dart';
import 'package:ditonton/domain/entities/tv_series_detail.dart';
import 'package:ditonton/presentation/provider/provider_states.dart';
import 'package:ditonton/presentation/provider/tv_series_notifier.dart';
import 'package:ditonton/presentation/widgets/tv_series_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class TVSeriesDetailPage extends StatefulWidget {
  const TVSeriesDetailPage({super.key, required this.id});
  static const routeName = '/tv/detail';
  final int id;

  @override
  State<TVSeriesDetailPage> createState() => _TVSeriesDetailPageState();
}

class _TVSeriesDetailPageState extends State<TVSeriesDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notifier = context.read<TVSeriesDetailNotifier>();
      notifier.fetchTVSeriesDetail(widget.id);
      notifier.loadWatchlistStatus(widget.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<TVSeriesDetailNotifier, TVSeriesDetailState>(
        builder: (_, state) {
          if (state.detailState == RequestState.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.detailState == RequestState.error ||
              state.tvSeries == null) {
            return Center(child: Text(state.message));
          }
          return _DetailContent(detail: state.tvSeries!, state: state);
        },
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.detail, required this.state});

  final TVSeriesDetail detail;
  final TVSeriesDetailState state;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 360,
          flexibleSpace: FlexibleSpaceBar(
            background: CachedNetworkImage(
              imageUrl: '$baseImageUrl${detail.posterPath ?? ''}',
              fit: BoxFit.cover,
              errorWidget: (_, _, _) => const Icon(Icons.tv_off, size: 64),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(detail.name, style: heading5),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(label: Text('${detail.numberOfSeasons} seasons')),
                  Chip(label: Text('${detail.numberOfEpisodes} episodes')),
                  if (detail.firstAirDate.isNotEmpty)
                    Chip(label: Text(detail.firstAirDate)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  RatingBarIndicator(
                    rating: detail.voteAverage / 2,
                    itemCount: 5,
                    itemSize: 22,
                    itemBuilder: (_, _) {
                      return const Icon(Icons.star, color: mikadoYellow);
                    },
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${detail.voteAverage.toStringAsFixed(1)} (${detail.voteCount})',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () async {
                  final notifier = context.read<TVSeriesDetailNotifier>();
                  if (state.isAddedToWatchlist) {
                    await notifier.removeFromWatchlist(detail);
                  } else {
                    await notifier.addWatchlist(detail);
                  }
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(notifier.state.watchlistMessage)),
                  );
                },
                icon: Icon(state.isAddedToWatchlist ? Icons.check : Icons.add),
                label: const Text('Watchlist'),
              ),
              const SizedBox(height: 12),
              Text(
                detail.genres.map((genre) => genre.name).join(', '),
                style: subtitle,
              ),
              const SizedBox(height: 16),
              Text('Synopsis', style: heading6),
              const SizedBox(height: 8),
              Text(
                detail.overview.isEmpty
                    ? 'Synopsis is not available.'
                    : detail.overview,
              ),
              const SizedBox(height: 20),
              _SeasonAndEpisodeSection(
                tvSeriesID: detail.id,
                seasons: detail.seasons,
                state: state,
              ),
              const SizedBox(height: 20),
              Text('Recommendations', style: heading6),
              const SizedBox(height: 8),
              if (state.recommendationState == RequestState.loading)
                const SizedBox(
                  height: 160,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (state.recommendationState == RequestState.error)
                Text(state.message)
              else if (state.recommendations.isEmpty)
                const Text('No recommendations available.')
              else
                SizedBox(
                  height: 210,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: state.recommendations.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (_, index) => TVSeriesCard(
                      state.recommendations[index],
                      horizontal: true,
                    ),
                  ),
                ),
              const SizedBox(height: 24),
            ]),
          ),
        ),
      ],
    );
  }
}

class _SeasonAndEpisodeSection extends StatelessWidget {
  const _SeasonAndEpisodeSection({
    required this.tvSeriesID,
    required this.seasons,
    required this.state,
  });

  final int tvSeriesID;
  final List<TVSeason> seasons;
  final TVSeriesDetailState state;

  @override
  Widget build(BuildContext context) {
    final regularSeasons = seasons
        .where((season) => season.seasonNumber > 0)
        .toList();
    if (regularSeasons.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Seasons & Episodes', style: heading6),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: regularSeasons.map((season) {
              final selected =
                  state.selectedSeason?.seasonNumber == season.seasonNumber;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  selected: selected,
                  label: Text('Season ${season.seasonNumber}'),
                  onSelected: (_) => context
                      .read<TVSeriesDetailNotifier>()
                      .fetchSeason(tvSeriesID, season.seasonNumber),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        if (state.seasonState == RequestState.loading)
          const Center(child: CircularProgressIndicator())
        else if (state.seasonState == RequestState.error)
          Text(state.message)
        else if (state.selectedSeason == null ||
            state.selectedSeason!.episodes.isEmpty)
          const Text('Episode information is not available.')
        else
          ...state.selectedSeason!.episodes.map(
            (episode) => _EpisodeCard(episode: episode),
          ),
      ],
    );
  }
}

class _EpisodeCard extends StatelessWidget {
  const _EpisodeCard({required this.episode});

  final TVEpisode episode;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 120,
                height: 68,
                child: CachedNetworkImage(
                  imageUrl: '$baseImageUrl${episode.stillPath ?? ''}',
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => const Icon(Icons.tv),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${episode.episodeNumber}. ${episode.name}',
                    style: subtitle,
                  ),
                  if (episode.airDate != null || episode.runtime != null)
                    Text(
                      [
                        if (episode.airDate != null) episode.airDate!,
                        if (episode.runtime != null) '${episode.runtime} min',
                      ].join(' • '),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  const SizedBox(height: 4),
                  Text(
                    episode.overview.isEmpty
                        ? 'Overview is not available.'
                        : episode.overview,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
