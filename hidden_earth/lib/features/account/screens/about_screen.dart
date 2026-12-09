import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _packageInfo;

  @override
  void initState() {
    super.initState();
    _packageInfo = PackageInfo.fromPlatform();
  }

  String get _buildMode {
    if (kReleaseMode) return 'Release';
    if (kProfileMode) return 'Profile';
    return 'Debug';
  }

  Widget _informationTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: SelectableText(value),
    );
  }

  Widget _versionSection() {
    return FutureBuilder<PackageInfo>(
      future: _packageInfo,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Version'),
            subtitle: Text('Loading...'),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return const ListTile(
            leading: Icon(Icons.error_outline),
            title: Text('Version'),
            subtitle: Text('Unable to load version'),
          );
        }

        final info = snapshot.data!;

        return Column(
          children: [
            _informationTile(
              icon: Icons.verified_outlined,
              title: 'App Version',
              value: '${info.version}+${info.buildNumber}',
            ),
            _informationTile(
              icon: Icons.android,
              title: 'Package ID',
              value: info.packageName,
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('About Hidden Earth'),
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 16),
              Icon(Icons.public, size: 75, color: colors.primary),
              const SizedBox(height: 16),
              Text(
                'Hidden Earth',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                'Discover hidden places around the world.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              Card(
                child: Column(
                  children: [
                    _versionSection(),
                    const Divider(height: 1),
                    _informationTile(
                      icon: Icons.build_outlined,
                      title: 'Build Mode',
                      value: _buildMode,
                    ),
                    _informationTile(
                      icon: Icons.settings_outlined,
                      title: 'Environment',
                      value: Env.name,
                    ),
                    _informationTile(
                      icon: Icons.storage_outlined,
                      title: 'Data Mode',
                      value: Env.useFakes ? 'Fake Repositories' : 'Real API',
                    ),
                    _informationTile(
                      icon: Icons.cloud_outlined,
                      title: 'API Host',
                      value: Env.host,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Open Source Licenses'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    showLicensePage(
                      context: context,
                      applicationName: 'Hidden Earth',
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              Text(
                'Made with Flutter',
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
