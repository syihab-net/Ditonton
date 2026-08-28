import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/presentation/provider/provider_states.dart';
import 'package:ditonton/presentation/provider/tv_series_notifier.dart';
import 'package:ditonton/presentation/widgets/tv_series_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TVSeriesSearchPage extends StatelessWidget {
  const TVSeriesSearchPage({super.key});
  static const routeName = '/tv/search';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search TV Series')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              autofocus: true,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'TV series title',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onSubmitted: context
                  .read<TVSeriesSearchNotifier>()
                  .fetchTVSeriesSearch,
            ),
            const SizedBox(height: 12),
            Expanded(
              child:
                  BlocBuilder<TVSeriesSearchNotifier, TVSeriesCollectionState>(
                    builder: (_, state) {
                      if (state.status == RequestState.loading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (state.status == RequestState.error) {
                        return Center(child: Text(state.message));
                      }
                      if (state.status == RequestState.empty) {
                        return const Center(
                          child: Text('Enter a title to search.'),
                        );
                      }
                      if (state.items.isEmpty) {
                        return const Center(
                          child: Text('TV series not found.'),
                        );
                      }
                      return ListView.builder(
                        itemCount: state.items.length,
                        itemBuilder: (_, index) {
                          return TVSeriesCard(state.items[index]);
                        },
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
