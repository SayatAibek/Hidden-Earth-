import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../account/screens/about_screen.dart';
import '../models/opentripmap_place.dart';
import '../providers/opentripmap_explore_notifier.dart';
import '../repositories/opentripmap_source.dart';
import '../widgets/debounced_destination_search.dart';
import 'opentripmap_details_screen.dart';

class OpenTripMapExploreScreen extends StatefulWidget {
  const OpenTripMapExploreScreen({super.key});

  @override
  State<OpenTripMapExploreScreen> createState() =>
      _OpenTripMapExploreScreenState();
}

class _OpenTripMapExploreScreenState extends State<OpenTripMapExploreScreen> {
  int _searchResetVersion = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<OpenTripMapExploreNotifier>().search('');
    });
  }

  Future<void> _searchWorldwide(String destination) {
    return context.read<OpenTripMapExploreNotifier>().searchLocation(
      destination,
    );
  }

  void _selectRegion(
    OpenTripMapExploreNotifier notifier,
    ExploreRegion region,
  ) {
    setState(() {
      _searchResetVersion++;
    });

    notifier.selectRegion(region);
  }

  void _openAbout() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const AboutScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<OpenTripMapExploreNotifier>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hidden Earth'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'About Hidden Earth',
            icon: const Icon(Icons.info_outline),
            onPressed: _openAbout,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1300),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(notifier),
              Expanded(child: _content(notifier)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(OpenTripMapExploreNotifier notifier) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Discover hidden places',
            style: Theme.of(context).textTheme.headlineSmall,
          ),

          const SizedBox(height: 8),

          const Text('Explore natural wonders around the world.'),

          const SizedBox(height: 16),

          // F4: worldwide search with 500 ms debounce.
          DebouncedDestinationSearch(
            key: ValueKey(_searchResetVersion),
            onSearch: _searchWorldwide,
          ),

          const SizedBox(height: 16),

          Text(
            'Popular destinations',
            style: Theme.of(context).textTheme.titleMedium,
          ),

          const SizedBox(height: 10),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ExploreRegion.values.map((region) {
              return ChoiceChip(
                label: Text(region.title),
                selected: notifier.region == region,
                onSelected: notifier.isLoading
                    ? null
                    : (_) => _selectRegion(notifier, region),
              );
            }).toList(),
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              const Icon(Icons.place_outlined, size: 19),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Natural places near '
                  '${notifier.locationLabel}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _content(OpenTripMapExploreNotifier notifier) {
    // Loading state.
    if (notifier.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Error state.
    final error = notifier.error;

    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56),
            const SizedBox(height: 12),
            Text(error.message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: notifier.retry, child: const Text('Retry')),
          ],
        ),
      );
    }

    // Empty state.
    if (notifier.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.travel_explore, size: 48),
            const SizedBox(height: 12),
            const Text(
              'No natural places found in this area.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: notifier.retry,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    // F6: responsive Grid / List layout.
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;

        return RefreshIndicator(
          onRefresh: notifier.retry,
          child: isWide
              ? GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 420,
                    mainAxisExtent: 128,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemCount: notifier.places.length,
                  itemBuilder: (context, index) {
                    return _PlaceCard(place: notifier.places[index]);
                  },
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: notifier.places.length,
                  itemBuilder: (context, index) {
                    return _PlaceCard(place: notifier.places[index]);
                  },
                ),
        );
      },
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.place});

  final OpenTripMapPlace place;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          final repository = context.read<OpenTripMapSource>();

          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => OpenTripMapDetailsScreen(
                place: place,
                repository: repository,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 76,
                height: 82,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.landscape_outlined, size: 38),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),

                    const SizedBox(height: 6),

                    Text(
                      place.category,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),

                    if (place.distance case final double distance)
                      Text(
                        '${(distance / 1000).toStringAsFixed(1)} km away',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),

              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
