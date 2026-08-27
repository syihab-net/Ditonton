import 'package:cached_network_image/cached_network_image.dart';
import 'package:ditonton/common/constants.dart';
import 'package:ditonton/domain/entities/tv_series.dart';
import 'package:ditonton/presentation/pages/tv_series_detail_page.dart';
import 'package:flutter/material.dart';

class TVSeriesCard extends StatelessWidget {
  const TVSeriesCard(
    this.tvSeries, {
    super.key,
    this.horizontal = false,
    this.onTap,
  });

  final TVSeries tvSeries;
  final bool horizontal;
  final Future<void> Function()? onTap;

  @override
  Widget build(BuildContext context) {
    final image = CachedNetworkImage(
      imageUrl: '$baseImageUrl${tvSeries.posterPath ?? ''}',
      fit: BoxFit.cover,
      placeholder: (_, __) => const Center(child: CircularProgressIndicator()),
      errorWidget: (_, __, ___) => const Center(child: Icon(Icons.tv_off)),
    );
    return InkWell(
      onTap: () async {
        if (onTap != null) {
          await onTap!();
          return;
        }
        await Navigator.pushNamed(
          context,
          TVSeriesDetailPage.routeName,
          arguments: tvSeries.id,
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: horizontal
          ? SizedBox(
              width: 125,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(width: 125, child: image),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tvSeries.name ?? '-',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            )
          : Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(width: 85, height: 125, child: image),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tvSeries.name ?? '-', style: heading6),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: mikadoYellow,
                                size: 18,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                (tvSeries.voteAverage ?? 0).toStringAsFixed(1),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tvSeries.overview?.isNotEmpty == true
                                ? tvSeries.overview!
                                : 'Overview is not available.',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
