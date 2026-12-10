import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_error_message.dart';
import '../../account/screens/about_screen.dart';
import '../models/opentripmap_place.dart';
import '../providers/opentripmap_explore_notifier.dart';
import '../repositories/opentripmap_source.dart';
import '../widgets/debounced_destination_search.dart';
import '../widgets/opentripmap_place_image.dart';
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
              if (notifier.isStale) _staleBanner(notifier),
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
                  'Natural places near ${notifier.locationLabel}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _staleBanner(OpenTripMapExploreNotifier notifier) {
    final cachedAt = notifier.cacheSavedAt;

    final age = cachedAt == null
        ? 'Cache age unknown'
        : _formatAge(DateTime.now().difference(cachedAt));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Icon(Icons.cloud_off_outlined),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Offline: showing saved places. $age.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              TextButton(
                onPressed: notifier.isLoading ? null : notifier.retry,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatAge(Duration age) {
    if (age.isNegative || age.inMinutes < 1) {
      return 'Saved just now';
    }

    if (age.inMinutes < 60) {
      return 'Saved ${age.inMinutes} min ago';
    }

    if (age.inHours < 24) {
      return 'Saved ${age.inHours} h ago';
    }

    return 'Saved ${age.inDays} d ago';
  }

  Widget _content(OpenTripMapExploreNotifier notifier) {
    if (notifier.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final error = notifier.error;

    if (error != null) {
      return _errorState(notifier, apiErrorMessage(error));
    }

    if (notifier.isEmpty) {
      return _emptyState(notifier);
    }

    return _placesList(notifier);
  }

  Widget _errorState(OpenTripMapExploreNotifier notifier, String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 56),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: notifier.retry, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _emptyState(OpenTripMapExploreNotifier notifier) {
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

  Widget _placesList(OpenTripMapExploreNotifier notifier) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;

        return RefreshIndicator(
          onRefresh: notifier.retry,
          child: isWide
              ? GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 430,
                    mainAxisExtent: 152,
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

  void _openDetails(BuildContext context) {
    final repository = context.read<OpenTripMapSource>();

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            OpenTripMapDetailsScreen(place: place, repository: repository),
      ),
    );
  }

  Widget _thumbnail(BuildContext context) {
    return OpenTripMapPlaceImage(
      key: ValueKey(place.xid),
      xid: place.xid,
      source: context.read<OpenTripMapSource>(),
      width: 104,
      height: 104,
    );
  }

  Widget _placeInformation(BuildContext context) {
    return Column(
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
        Text(place.category, style: Theme.of(context).textTheme.bodySmall),
        if (place.distance case final double distance)
          Text(
            '${(distance / 1000).toStringAsFixed(1)} km away',
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openDetails(context),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _thumbnail(context),
              const SizedBox(width: 12),
              Expanded(child: _placeInformation(context)),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
