import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../collection/models/saved_place.dart';
import '../../collection/providers/collection_notifier.dart';
import '../models/opentripmap_place.dart';
import '../repositories/opentripmap_source.dart';

class OpenTripMapDetailsScreen extends StatefulWidget {
  const OpenTripMapDetailsScreen({
    super.key,
    required this.place,
    required this.repository,
  });

  final OpenTripMapPlace place;
  final OpenTripMapSource repository;

  @override
  State<OpenTripMapDetailsScreen> createState() =>
      _OpenTripMapDetailsScreenState();
}

class _OpenTripMapDetailsScreenState extends State<OpenTripMapDetailsScreen> {
  late Future<Map<String, dynamic>> _details;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  void _loadDetails() {
    _details = widget.repository.getPlaceDetails(widget.place.xid);
  }

  Future<void> _savePlace(String? imageUrl) async {
    final notifier = context.read<CollectionNotifier>();

    final draft = SavedPlace(
      placeId: widget.place.xid,
      name: widget.place.name,
      country: '',
      category: widget.place.category,
      status: 'wishlist',
      imageUrl: imageUrl ?? '',
    );

    final success = await notifier.savePlace(draft);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Saved to My Places!'
              : notifier.error ?? 'Could not save place',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.place.name)),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _details,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Unable to load place details.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => setState(_loadDetails),
                    child: const Text('Retry'),
                  ),
                  const SizedBox(height: 12),
                  _saveButton(null),
                ],
              ),
            );
          }

          final data = snapshot.data;

          if (data == null) {
            return const Center(child: Text('No information available.'));
          }

          return _detailsContent(data);
        },
      ),
    );
  }

  Widget _saveButton(String? imageUrl) {
    return Consumer<CollectionNotifier>(
      builder: (context, notifier, child) {
        final alreadySaved = notifier.isSaved(widget.place.xid);

        return FilledButton.icon(
          onPressed: notifier.isBusy || alreadySaved
              ? null
              : () => _savePlace(imageUrl),
          icon: Icon(
            alreadySaved ? Icons.bookmark : Icons.bookmark_add_outlined,
          ),
          label: Text(
            alreadySaved
                ? 'Already Saved'
                : notifier.isBusy
                ? 'Saving...'
                : 'Save to My Places',
          ),
        );
      },
    );
  }

  Widget _detailsContent(Map<String, dynamic> data) {
    final preview = data['preview'];

    final previewUrl = preview is Map ? preview['source'] : null;

    final imageValue = previewUrl ?? data['image'];

    final imageUrl = imageValue is String && imageValue.isNotEmpty
        ? imageValue
        : null;

    final extracts = data['wikipedia_extracts'];
    final info = data['info'];

    final description =
        (extracts is Map ? extracts['text'] as String? : null) ??
        (info is Map ? info['descr'] as String? : null) ??
        'No description available.';

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 260,
                    child: imageUrl != null
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Center(
                              child: Icon(Icons.landscape, size: 90),
                            ),
                          )
                        : const Center(child: Icon(Icons.landscape, size: 90)),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  widget.place.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                Chip(label: Text(widget.place.category)),
                const SizedBox(height: 16),
                Text(description),
                const SizedBox(height: 20),
                Text('OpenTripMap ID: ${widget.place.xid}'),
                if (widget.place.latitude != null &&
                    widget.place.longitude != null)
                  Text(
                    'Coordinates: '
                    '${widget.place.latitude}, '
                    '${widget.place.longitude}',
                  ),
                const SizedBox(height: 24),
                _saveButton(imageUrl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
