import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../collection/providers/collection_notifier.dart';
import '../providers/auth_notifier.dart';
import '../widgets/profile_photo_card.dart';
import 'about_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.onOpenMyPlaces});

  final VoidCallback onOpenMyPlaces;

  void _openSettings(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));
  }

  void _openAbout(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const AboutScreen()));
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Log out?'),
          content: const Text('Do you want to leave your demo account?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    final auth = context.read<AuthNotifier>();
    final success = await auth.logout();

    if (!context.mounted || success) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(auth.error ?? 'Could not sign out.')),
    );
  }

  Widget _header(BuildContext context, AuthNotifier auth) {
    return Column(
      children: [
        const ProfilePhotoCard(),
        const SizedBox(height: 14),
        Text(
          auth.user?.displayName ?? 'Guest Explorer',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          auth.user?.email ?? 'Your journey around the world',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _statCard(
    BuildContext context,
    String title,
    int count,
    IconData icon,
  ) {
    return SizedBox(
      width: 150,
      height: 150,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 10),
              Text('$count', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(title, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statistics(BuildContext context, CollectionNotifier collection) {
    final places = collection.places;

    final wishlist = places.where((place) => place.status == 'wishlist').length;

    final planned = places.where((place) => place.status == 'planned').length;

    final visited = places.where((place) => place.status == 'visited').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'My Travel Statistics',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        if (collection.isLoading) const LinearProgressIndicator(),
        if (collection.error != null)
          Text(
            'Could not refresh statistics.',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _statCard(
              context,
              'Saved Places',
              places.length,
              Icons.bookmark_outline,
            ),
            _statCard(context, 'Wishlist', wishlist, Icons.favorite_border),
            _statCard(context, 'Planned', planned, Icons.event_outlined),
            _statCard(context, 'Visited', visited, Icons.check_circle_outline),
          ],
        ),
      ],
    );
  }

  Widget _action({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Widget _actions(BuildContext context, AuthNotifier auth) {
    return Column(
      children: [
        _action(
          icon: Icons.bookmarks_outlined,
          title: 'My Places',
          subtitle: 'Manage your saved destinations',
          onTap: onOpenMyPlaces,
        ),
        const SizedBox(height: 8),
        _action(
          icon: Icons.settings_outlined,
          title: 'Settings',
          subtitle: 'Appearance and app preferences',
          onTap: () => _openSettings(context),
        ),
        const SizedBox(height: 8),
        _action(
          icon: Icons.info_outline,
          title: 'About Hidden Earth',
          subtitle: 'Version, build and environment',
          onTap: () => _openAbout(context),
        ),
        const SizedBox(height: 8),
        _action(
          icon: Icons.logout,
          title: 'Log Out',
          subtitle: 'End your demo session',
          onTap: auth.isBusy ? null : () => _logout(context),
        ),
      ],
    );
  }

  Widget _footer() {
    return const Column(
      children: [
        Text('Hidden Earth', style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 6),
        Text(
          'Discover, save and explore remarkable '
          'places around the world.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final collection = context.watch<CollectionNotifier>();
    final auth = context.watch<AuthNotifier>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Refresh statistics',
            onPressed: collection.isLoading || collection.isBusy
                ? null
                : collection.load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _header(context, auth),
              const SizedBox(height: 28),
              _statistics(context, collection),
              const SizedBox(height: 26),
              _actions(context, auth),
              const SizedBox(height: 24),
              _footer(),
            ],
          ),
        ),
      ),
    );
  }
}
