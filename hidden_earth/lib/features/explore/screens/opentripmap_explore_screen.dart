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

/// New editorial-style Explore UI. Repository and API behavior are unchanged.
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
    setState(() => _searchResetVersion++);
    notifier.selectRegion(region);
  }

  void _openAbout() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const AboutScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<OpenTripMapExploreNotifier>();
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.terrain, color: colors.primary, size: 25),
            const SizedBox(width: 9),
            const Text('Hidden Earth'),
          ],
        ),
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
          constraints: const BoxConstraints(maxWidth: 1200),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final columns = width >= 1000
                  ? 4
                  : width >= 600
                  ? 3
                  : width >= 360
                  ? 2
                  : 1;

              return RefreshIndicator(
                onRefresh: notifier.retry,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(child: _header(notifier)),
                    if (notifier.isStale)
                      SliverToBoxAdapter(child: _staleBanner(notifier)),
                    _results(notifier, columns),
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _header(OpenTripMapExploreNotifier notifier) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DISCOVER THE WORLD',
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.3,
            ),
          ),
          const SizedBox(height: 9),
          Text('Discover hidden places', style: theme.textTheme.headlineLarge),
          const SizedBox(height: 7),
          Text(
            'Explore natural wonders around the world.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurface.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 22),
          DebouncedDestinationSearch(
            key: ValueKey(_searchResetVersion),
            onSearch: _searchWorldwide,
          ),
          const SizedBox(height: 24),
          _featuredBanner(notifier),
          const SizedBox(height: 25),
          Text('Popular destinations', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 14),
          Wrap(
            spacing: 9,
            runSpacing: 10,
            children: [
              for (final region in ExploreRegion.values)
                ChoiceChip(
                  label: Text(region.title),
                  selected: notifier.region == region,
                  showCheckmark: true,
                  checkmarkColor: colors.primary,
                  selectedColor: colors.primaryContainer,
                  backgroundColor: colors.surface,
                  side: BorderSide(color: colors.outline, width: 1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 10,
                  ),
                  onSelected: notifier.isLoading
                      ? null
                      : (_) => _selectRegion(notifier, region),
                ),
            ],
          ),
          const SizedBox(height: 25),
          Row(
            children: [
              Icon(Icons.place_outlined, color: colors.primary, size: 21),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Natural places near ${notifier.locationLabel}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontFamily: null,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _featuredBanner(OpenTripMapExploreNotifier notifier) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.primary,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: notifier.isLoading
            ? null
            : () => _selectRegion(notifier, ExploreRegion.almaty),
        child: SizedBox(
          width: double.infinity,
          height: 190,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/places/almaty.jpg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return ColoredBox(color: colors.primary);
                },
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xEF13291A),
                      Color(0xAE1A3B24),
                      Color(0x00224429),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'FEATURED DESTINATION',
                            style: TextStyle(
                              color: Color(0xFFE9EEDB),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Hidden valleys\nof Central Asia',
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'serif',
                              fontSize: 27,
                              fontWeight: FontWeight.w700,
                              height: 1.07,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Discover the nature of Almaty.',
                            style: TextStyle(
                              color: Color(0xFFF3F2E7),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: const Color(0xFFDCE8CA),
                      child: Icon(Icons.arrow_forward, color: colors.primary),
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

  Widget _staleBanner(OpenTripMapExploreNotifier notifier) {
    final savedAt = notifier.cacheSavedAt;
    final age = savedAt == null
        ? 'Cache age unknown'
        : _formatAge(DateTime.now().difference(savedAt));
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.primaryContainer,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.outline),
        ),
        child: Row(
          children: [
            Icon(Icons.cloud_off_outlined, color: colors.primary),
            const SizedBox(width: 8),
            Expanded(child: Text('Offline: showing saved places. $age.')),
            TextButton(
              onPressed: notifier.isLoading ? null : notifier.retry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatAge(Duration age) {
    if (age.isNegative || age.inMinutes < 1) return 'Saved just now';
    if (age.inMinutes < 60) return 'Saved ${age.inMinutes} min ago';
    if (age.inHours < 24) return 'Saved ${age.inHours} h ago';
    return 'Saved ${age.inDays} d ago';
  }

  Widget _results(OpenTripMapExploreNotifier notifier, int columns) {
    if (notifier.isLoading) {
      return const SliverToBoxAdapter(
        child: SizedBox(
          height: 190,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final error = notifier.error;
    if (error != null) {
      return SliverToBoxAdapter(
        child: _messageState(
          icon: Icons.error_outline,
          text: apiErrorMessage(error),
          buttonText: 'Retry',
          onRetry: notifier.retry,
        ),
      );
    }

    if (notifier.isEmpty) {
      return SliverToBoxAdapter(
        child: _messageState(
          icon: Icons.travel_explore,
          text: 'No natural places found in this area.',
          buttonText: 'Try again',
          onRetry: notifier.retry,
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          mainAxisExtent: columns == 1 ? 290 : 245,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => _PlaceCard(
            place: notifier.places[index],
            regionKey: notifier.region?.name ?? notifier.locationLabel,
          ),
          childCount: notifier.places.length,
        ),
      ),
    );
  }

  Widget _messageState({
    required IconData icon,
    required String text,
    required String buttonText,
    required VoidCallback onRetry,
  }) {
    return SizedBox(
      height: 210,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 43),
            const SizedBox(height: 10),
            Text(text, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: Text(buttonText)),
          ],
        ),
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.place, required this.regionKey});

  final OpenTripMapPlace place;
  final String regionKey;

  void _openDetails(BuildContext context) {
    final repository = context.read<OpenTripMapSource>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            OpenTripMapDetailsScreen(place: place, repository: repository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final distance = place.distance;

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
        side: BorderSide(color: colors.outline, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openDetails(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: OpenTripMapPlaceImage(
                  key: ValueKey(place.xid),
                  xid: place.xid,
                  source: context.read<OpenTripMapSource>(),
                  regionKey: regionKey,
                  placeName: place.name,
                  latitude: place.latitude,
                  longitude: place.longitude,
                  width: double.infinity,
                  height: double.infinity,
                  radius: 15,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 7, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          place.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          distance == null
                              ? place.category
                              : '${place.category} · '
                                    '${(distance / 1000).toStringAsFixed(1)} km away',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      Icons.arrow_forward,
                      color: colors.primary,
                      size: 17,
                    ),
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
