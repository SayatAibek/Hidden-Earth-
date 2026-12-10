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

  Widget _tile(IconData icon, String title, String value) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: SelectableText(value),
    );
  }

  Widget _version() {
    return FutureBuilder<PackageInfo>(
      future: _packageInfo,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _tile(Icons.info_outline, 'Version', 'Loading...');
        }

        final info = snapshot.data;

        if (snapshot.hasError || info == null) {
          return _tile(Icons.error_outline, 'Version', 'Unavailable');
        }

        return Column(
          children: [
            _tile(
              Icons.verified_outlined,
              'App Version',
              '${info.version}+${info.buildNumber}',
            ),
            _tile(Icons.android, 'Package ID', info.packageName),
          ],
        );
      },
    );
  }

  Widget _details() {
    return Card(
      child: Column(
        children: [
          _version(),
          const Divider(height: 1),
          _tile(Icons.build_outlined, 'Build Mode', _buildMode),
          _tile(Icons.settings_outlined, 'Environment', Env.name),
          _tile(
            Icons.storage_outlined,
            'Data Mode',
            Env.useFakes ? 'Fake Repositories' : 'Real API',
          ),
          _tile(Icons.cloud_outlined, 'API Host', Env.host),
        ],
      ),
    );
  }

  Widget _licenses(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.description_outlined),
        title: const Text('Open Source Licenses'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          showLicensePage(context: context, applicationName: 'Hidden Earth');
        },
      ),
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
              Icon(Icons.public, size: 72, color: colors.primary),
              const SizedBox(height: 12),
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
              const SizedBox(height: 22),
              _details(),
              const SizedBox(height: 12),
              _licenses(context),
              const SizedBox(height: 20),
              const Text('Made with Flutter', textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
