import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../explore/repositories/opentripmap_source.dart';
import '../models/enriched_saved_place.dart';
import '../models/saved_place.dart';

class SavedPlaceLiveDetailsScreen extends StatefulWidget {
  const SavedPlaceLiveDetailsScreen({super.key, required this.place});

  final SavedPlace place;

  @override
  State<SavedPlaceLiveDetailsScreen> createState() =>
      _SavedPlaceLiveDetailsScreenState();
}

class _SavedPlaceLiveDetailsScreenState
    extends State<SavedPlaceLiveDetailsScreen> {
  late Future<EnrichedSavedPlace> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetchDetails();
  }

  Future<EnrichedSavedPlace> _fetchDetails() async {
    final xid = widget.place.placeId.trim();

    if (xid.isEmpty) {
      throw const FormatException('This saved place has no OpenTripMap ID.');
    }

    final source = context.read<OpenTripMapSource>();
    final details = await source.getPlaceDetails(xid);

    return EnrichedSavedPlace.join(saved: widget.place, details: details);
  }

  void _retry() {
    setState(() {
      _future = _fetchDetails();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Place Details'),
        centerTitle: true,
      ),
      body: FutureBuilder<EnrichedSavedPlace>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || snapshot.data == null) {
            return _errorBody();
          }

          return _detailsBody(snapshot.data!);
        },
      ),
    );
  }

  Widget _errorBody() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),
        const Icon(Icons.wifi_off_outlined, size: 52),
        const SizedBox(height: 16),
        const Text(
          'OpenTripMap information unavailable',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Your saved information is still available.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Center(
          child: FilledButton.icon(
            onPressed: _retry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ),
        const SizedBox(height: 24),
        _savedDetails(widget.place),
      ],
    );
  }

  Widget _detailsBody(EnrichedSavedPlace place) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (place.imageUrl.isNotEmpty) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              place.imageUrl,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox(
                  height: 100,
                  child: Center(
                    child: Icon(Icons.landscape_outlined, size: 50),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
        Text(place.title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(label: Text(place.category)),
            if (place.country.isNotEmpty) Chip(label: Text(place.country)),
          ],
        ),
        const SizedBox(height: 16),
        _sectionTitle('OpenTripMap information'),
        const SizedBox(height: 8),
        Text(
          place.description.isEmpty
              ? 'No description available.'
              : place.description,
        ),
        const SizedBox(height: 12),
        if (place.latitude != null && place.longitude != null)
          _detailRow(
            'Coordinates',
            '${place.latitude!.toStringAsFixed(5)}, '
                '${place.longitude!.toStringAsFixed(5)}',
          ),
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 12),
        _savedDetails(place.saved),
        const SizedBox(height: 20),
        const Text(
          'Place information: OpenTripMap '
          '(may be cached when offline).\n'
          'Personal information: MockAPI.',
          style: TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Widget _savedDetails(SavedPlace saved) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('My saved information'),
        const SizedBox(height: 8),
        _detailRow('Status', saved.status),
        _detailRow('Rating', '${saved.rating}/5'),
        _detailRow('Budget', saved.budget.toStringAsFixed(0)),
        if (saved.visitDate.isNotEmpty)
          _detailRow('Visit date', saved.visitDate),
        _detailRow(
          'Notes',
          saved.notes.isEmpty ? 'No notes yet.' : saved.notes,
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Text(title, style: Theme.of(context).textTheme.titleLarge);
  }

  Widget _detailRow(String label, String value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Text(label),
      subtitle: Text(value),
    );
  }
}
