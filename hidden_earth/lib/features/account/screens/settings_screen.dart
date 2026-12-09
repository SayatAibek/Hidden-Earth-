import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../explore/providers/opentripmap_explore_notifier.dart';
import '../providers/theme_settings_notifier.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<ThemeSettingsNotifier>();

    final destinations = ExploreRegion.values;

    final selectedDestination =
        destinations.any((region) => region.name == settings.defaultDestination)
        ? settings.defaultDestination
        : ExploreRegion.uyuni.name;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), centerTitle: true),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Appearance', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              const Text('Choose how Hidden Earth looks.'),
              const SizedBox(height: 20),

              _themeOption(
                settings: settings,
                mode: ThemeMode.system,
                title: 'System',
                subtitle: 'Follow your device appearance',
                icon: Icons.brightness_auto_outlined,
              ),

              _themeOption(
                settings: settings,
                mode: ThemeMode.light,
                title: 'Light',
                subtitle: 'Use the light theme',
                icon: Icons.light_mode_outlined,
              ),

              _themeOption(
                settings: settings,
                mode: ThemeMode.dark,
                title: 'Dark',
                subtitle: 'Use the dark theme',
                icon: Icons.dark_mode_outlined,
              ),

              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              Text(
                'Explore preferences',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Choose the destination shown '
                'when the app starts.',
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                key: ValueKey(selectedDestination),
                initialValue: selectedDestination,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Default destination',
                  prefixIcon: Icon(Icons.public_outlined),
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final region in destinations)
                    DropdownMenuItem<String>(
                      value: region.name,
                      child: Text(region.title),
                    ),
                ],
                onChanged: settings.isLoading || settings.isSaving
                    ? null
                    : (value) async {
                        if (value != null) {
                          await settings.setDefaultDestination(value);
                        }
                      },
              ),

              const SizedBox(height: 8),
              const Text(
                'Your selected destination '
                'will appear after restarting the app.',
              ),

              if (settings.isSaving) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
              ],

              if (settings.error != null) ...[
                const SizedBox(height: 12),
                Text(
                  settings.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],

              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 12),

              Text('About', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),

              const ListTile(
                leading: Icon(Icons.travel_explore),
                title: Text('Hidden Earth'),
                subtitle: Text(
                  'Discover remarkable places '
                  'around the world.',
                ),
              ),

              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Version'),
                subtitle: Text('Development version'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _themeOption({
    required ThemeSettingsNotifier settings,
    required ThemeMode mode,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final isSelected = settings.themeMode == mode;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          selected: isSelected,
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: Icon(
            isSelected ? Icons.check_circle : Icons.circle_outlined,
          ),
          onTap: settings.isSaving || settings.isLoading
              ? null
              : () => settings.setThemeMode(mode),
        ),
      ),
    );
  }
}
