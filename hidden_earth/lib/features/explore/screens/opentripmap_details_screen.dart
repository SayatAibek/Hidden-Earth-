import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../collection/models/saved_place.dart';
import '../../collection/providers/collection_notifier.dart';
import '../models/opentripmap_place.dart';
import '../repositories/opentripmap_source.dart';
import '../widgets/opentripmap_place_image.dart';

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

  void _retry() {
    setState(_loadDetails);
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

    if (!mounted) return;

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

  String? _imageUrl(Map<String, dynamic> data) {
    final preview = data['preview'];

    final value = preview is Map
        ? preview['source'] ?? data['image']
        : data['image'];

    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }

    return null;
  }

  String _description(Map<String, dynamic> data) {
    final extracts = data['wikipedia_extracts'];
    final info = data['info'];

    final wiki = extracts is Map ? extracts['text'] : null;
    final description = info is Map ? info['descr'] : null;

    if (wiki is String && wiki.trim().isNotEmpty) {
      return wiki;
    }

    if (description is String && description.trim().isNotEmpty) {
      return description;
    }

    return 'No description available.';
  }

  Widget _placePhoto(Map<String, dynamic> data) {
    return OpenTripMapPlaceImage(
      xid: widget.place.xid,
      source: widget.repository,
      placeName: widget.place.name,
      latitude: widget.place.latitude,
      longitude: widget.place.longitude,
      imageUrl: _imageUrl(data),
      width: double.infinity,
      height: 260,
      radius: 20,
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

  Widget _coordinates() {
    final latitude = widget.place.latitude;
    final longitude = widget.place.longitude;

    if (latitude == null || longitude == null) {
      return const SizedBox.shrink();
    }

    return Text('Coordinates: $latitude, $longitude');
  }

  Widget _detailsContent(Map<String, dynamic> data) {
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _placePhoto(data),
                const SizedBox(height: 20),
                Text(
                  widget.place.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                Chip(label: Text(widget.place.category)),
                const SizedBox(height: 16),
                Text(_description(data)),
                const SizedBox(height: 20),
                Text('OpenTripMap ID: ${widget.place.xid}'),
                _coordinates(),
                const SizedBox(height: 24),
                _saveButton(_imageUrl(data)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _errorContent() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Unable to load place details.'),
          const SizedBox(height: 12),
          FilledButton(onPressed: _retry, child: const Text('Retry')),
          const SizedBox(height: 12),
          _saveButton(null),
        ],
      ),
    );
  }

  Widget _body() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _details,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return _errorContent();
        }

        final data = snapshot.data;

        if (data == null) {
          return const Center(child: Text('No information available.'));
        }

        return _detailsContent(data);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.place.name)),
      body: _body(),
    );
  }
}
