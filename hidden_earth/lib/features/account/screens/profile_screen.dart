import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../collection/providers/collection_notifier.dart';
import '../providers/auth_notifier.dart';
import 'login_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.onOpenMyPlaces});

  final VoidCallback onOpenMyPlaces;

  Future<void> _openLogin(BuildContext context) async {
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  Future<void> _openSettings(BuildContext context) async {
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => const SettingsScreen()));
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Do you want to leave your demo account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final auth = context.read<AuthNotifier>();
    final success = await auth.logout();

    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'You have signed out.'
              : auth.error ?? 'Could not sign out.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final collection = context.watch<CollectionNotifier>();
    final auth = context.watch<AuthNotifier>();

    final total = collection.places.length;

    final wishlist = collection.places
        .where((place) => place.status == 'wishlist')
        .length;

    final planned = collection.places
        .where((place) => place.status == 'planned')
        .length;

    final visited = collection.places
        .where((place) => place.status == 'visited')
        .length;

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
              // PROFILE AVATAR
              const CircleAvatar(
                radius: 42,
                backgroundColor: Color(0xFFD7EAE3),
                child: Icon(
                  Icons.person_outline,
                  size: 44,
                  color: Color(0xFF173B32),
                ),
              ),

              const SizedBox(height: 14),

              // USERNAME
              Text(
                auth.user?.displayName ?? 'Guest Explorer',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),

              const SizedBox(height: 6),

              // EMAIL OR SUBTITLE
              Text(
                auth.user?.email ?? 'Your journey around the world',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 28),

              // TRAVEL STATISTICS
              Text(
                'My Travel Statistics',
                style: Theme.of(context).textTheme.titleLarge,
              ),

              const SizedBox(height: 12),

              if (collection.isLoading) const LinearProgressIndicator(),

              if (collection.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Could not refresh statistics.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),

              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _statCard(
                    context,
                    'Saved Places',
                    total,
                    Icons.bookmark_outline,
                  ),
                  _statCard(
                    context,
                    'Wishlist',
                    wishlist,
                    Icons.favorite_border,
                  ),
                  _statCard(context, 'Planned', planned, Icons.event_outlined),
                  _statCard(
                    context,
                    'Visited',
                    visited,
                    Icons.check_circle_outline,
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // MY PLACES
              Card(
                child: ListTile(
                  leading: const Icon(Icons.bookmarks_outlined),
                  title: const Text('My Places'),
                  subtitle: const Text('Manage your saved destinations'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: onOpenMyPlaces,
                ),
              ),

              const SizedBox(height: 12),

              // LOGIN / LOGOUT
              Card(
                child: ListTile(
                  leading: Icon(auth.isSignedIn ? Icons.logout : Icons.login),
                  title: Text(auth.isSignedIn ? 'Log Out' : 'Demo Login'),
                  subtitle: Text(
                    auth.isSignedIn
                        ? 'End your demo session'
                        : 'Sign in as Demo Explorer',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: auth.isBusy
                      ? null
                      : () {
                          if (auth.isSignedIn) {
                            _logout(context);
                          } else {
                            _openLogin(context);
                          }
                        },
                ),
              ),

              const SizedBox(height: 12),

              // SETTINGS
              Card(
                child: ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('Settings'),
                  subtitle: const Text('Appearance and app preferences'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openSettings(context),
                ),
              ),

              const SizedBox(height: 24),

              // ABOUT APP
              const Text(
                'Hidden Earth',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 6),

              const Text(
                'Discover, save and explore remarkable '
                'places around the world.',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 12),

              const Text(
                'Demo session — real authentication '
                'will be connected later.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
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
      height: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 24,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 8),
              Text('$count', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
