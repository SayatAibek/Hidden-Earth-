import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/saved_place.dart';
import '../widgets/saved_place_region_image.dart';
import '../providers/collection_notifier.dart';
import 'edit_saved_place_screen.dart';
import 'saved_place_live_details_screen.dart';

class MyPlacesScreen extends StatelessWidget {
  const MyPlacesScreen({super.key});

  Future<void> _edit(BuildContext context, SavedPlace place) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EditSavedPlaceScreen(place: place)),
    );
  }

  Future<void> _openDetails(BuildContext context, SavedPlace place) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => SavedPlaceLiveDetailsScreen(place: place),
      ),
    );
  }

  Future<void> _delete(BuildContext context, SavedPlace place) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete place?'),
        content: Text('Remove ${place.name} from My Places?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final id = place.id;
    if (id == null) return;

    final notifier = context.read<CollectionNotifier>();
    final success = await notifier.deletePlace(id);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Place deleted successfully'
              : notifier.error ?? 'Could not delete place',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<CollectionNotifier>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Places'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Refresh saved places',
            onPressed: notifier.isLoading || notifier.isBusy
                ? null
                : notifier.load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _body(context, notifier),
    );
  }

  Widget _body(BuildContext context, CollectionNotifier notifier) {
    if (notifier.isLoading && !notifier.hasLoaded) {
      return const Center(child: CircularProgressIndicator());
    }

    if (notifier.error != null && notifier.places.isEmpty) {
      return _errorState(notifier);
    }

    if (notifier.places.isEmpty) {
      return _emptyState(notifier);
    }

    if (notifier.error != null) {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Material(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.wifi_off_outlined),
                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        'Could not refresh saved places. '
                        'Showing the last loaded items. '
                        '${notifier.error}',
                      ),
                    ),

                    TextButton(
                      onPressed: notifier.isLoading ? null : notifier.load,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Expanded(child: _responsivePlaces(context, notifier)),
        ],
      );
    }

    return _responsivePlaces(context, notifier);
  }

  Widget _errorState(CollectionNotifier notifier) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 54),
          const SizedBox(height: 12),

          Text(
            notifier.error ?? 'Something went wrong',
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 12),

          FilledButton(onPressed: notifier.load, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _emptyState(CollectionNotifier notifier) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.bookmark_border, size: 70),
          const SizedBox(height: 16),

          const Text('No saved places yet', style: TextStyle(fontSize: 20)),

          const SizedBox(height: 8),

          const Text(
            'Explore the world and save your favorites!',
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 16),

          OutlinedButton.icon(
            onPressed: notifier.load,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh'),
          ),
        ],
      ),
    );
  }

  Widget _responsivePlaces(BuildContext context, CollectionNotifier notifier) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 600;
            final places = notifier.places;

            return RefreshIndicator(
              onRefresh: notifier.load,
              child: isWide
                  ? GridView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisExtent: 248,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                          ),
                      itemCount: places.length,
                      itemBuilder: (context, index) {
                        return _gridCard(context, places[index], notifier);
                      },
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: places.length,
                      itemBuilder: (context, index) {
                        return _listCard(context, places[index], notifier);
                      },
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget _listCard(
    BuildContext context,
    SavedPlace place,
    CollectionNotifier notifier,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            _image(place),
            const SizedBox(width: 12),

            Expanded(child: _placeInformation(context, place)),

            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _detailsButton(context, place),
                _editButton(context, place, notifier),
                _deleteButton(context, place, notifier),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _gridCard(
    BuildContext context,
    SavedPlace place,
    CollectionNotifier notifier,
  ) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Expanded(
              child: Row(
                children: [
                  _image(place),
                  const SizedBox(width: 12),

                  Expanded(child: _placeInformation(context, place)),
                ],
              ),
            ),

            const Divider(),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _detailsButton(context, place),
                _editButton(context, place, notifier),
                _deleteButton(context, place, notifier),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeInformation(BuildContext context, SavedPlace place) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          place.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium,
        ),

        const SizedBox(height: 4),

        Text(
          place.country.isEmpty
              ? place.category
              : '${place.country} • ${place.category}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),

        const SizedBox(height: 6),

        Chip(label: Text(place.status), visualDensity: VisualDensity.compact),

        if (place.budget > 0)
          Text(
            'Budget: ${place.budget.toStringAsFixed(0)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }

  Widget _detailsButton(BuildContext context, SavedPlace place) {
    return IconButton(
      tooltip: 'View OpenTripMap details',
      onPressed: () => _openDetails(context, place),
      icon: const Icon(Icons.info_outline),
    );
  }

  Widget _editButton(
    BuildContext context,
    SavedPlace place,
    CollectionNotifier notifier,
  ) {
    return IconButton(
      tooltip: 'Edit',
      onPressed: notifier.isBusy ? null : () => _edit(context, place),
      icon: const Icon(Icons.edit_outlined),
    );
  }

  Widget _deleteButton(
    BuildContext context,
    SavedPlace place,
    CollectionNotifier notifier,
  ) {
    return IconButton(
      tooltip: 'Delete',
      onPressed: notifier.isBusy ? null : () => _delete(context, place),
      icon: const Icon(Icons.delete_outline),
    );
  }

  Widget _image(SavedPlace place) {
    return SavedPlaceRegionImage(
      place: place,
      placeholder: _placeholder(),
      width: 76,
      height: 96,
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFD7EAE3),
      child: const Icon(Icons.landscape_outlined, size: 36),
    );
  }
}
