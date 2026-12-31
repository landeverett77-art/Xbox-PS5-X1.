import 'package:flutter/material.dart';

/// Unified storefront library landing page. Discovery adapters attach here;
/// this screen deliberately reports unconnected providers honestly.
class UnifiedLibraryScreen extends StatelessWidget {
  const UnifiedLibraryScreen({super.key});

  static const _providers = <({String name, String detail, IconData icon})>[
    (name: 'Steam', detail: 'Local libraries · manifests · SteamKit network adapter', icon: Icons.sports_esports),
    (name: 'Xbox / PC Game Pass', detail: 'Windows app discovery · installed titles', icon: Icons.gamepad),
    (name: 'Epic Games', detail: 'Launcher library · install locations', icon: Icons.rocket_launch),
    (name: 'GOG Galaxy', detail: 'Installed games · launcher metadata', icon: Icons.grid_view),
    (name: 'Battle.net', detail: 'Installed titles · launcher integration', icon: Icons.shield),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF101820),
    appBar: AppBar(
      backgroundColor: const Color(0xFFE87518),
      foregroundColor: Colors.white,
      title: const Text('Unified Game Library'),
    ),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('One library across your PC storefronts',
          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w300)),
        const SizedBox(height: 8),
        const Text('Connect discovery providers independently. Local discovery will remain available without signing into a Steam account.',
          style: TextStyle(color: Colors.white70, height: 1.4)),
        const SizedBox(height: 18),
        _LibraryFeatureCard(
          icon: Icons.folder_open,
          title: 'Steam storage',
          subtitle: 'Read libraryfolders.vdf, inspect app manifests and report drive capacity.',
          status: 'Read-only parser foundation added',
        ),
        _LibraryFeatureCard(
          icon: Icons.swap_horiz,
          title: 'Move and migrate',
          subtitle: 'Preview source, destination, required space and affected files before a move.',
          status: 'Planned · confirmation required',
        ),
        _LibraryFeatureCard(
          icon: Icons.backup,
          title: 'Backup and restore',
          subtitle: 'Plan backups for game data, Workshop content and selected mod folders.',
          status: 'Planned · no files changed',
        ),
        const SizedBox(height: 20),
        const Text('Storefront providers', style: TextStyle(
          color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        for (final provider in _providers)
          Card(
            color: const Color(0xFF1D2B3A),
            child: ListTile(
              leading: Icon(provider.icon, color: const Color(0xFF62B8F5), size: 28),
              title: Text(provider.name, style: const TextStyle(color: Colors.white)),
              subtitle: Text(provider.detail, style: const TextStyle(color: Colors.white60)),
              trailing: const Chip(label: Text('Not connected')),
            ),
          ),
        const SizedBox(height: 12),
        const Text(
          'SteamKit is an optional network integration. It does not scan local folders; local Steam discovery uses the VDF and appmanifest files.',
          style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.4),
        ),
      ],
    ),
  );
}

class _LibraryFeatureCard extends StatelessWidget {
  const _LibraryFeatureCard({required this.icon, required this.title,
    required this.subtitle, required this.status});
  final IconData icon;
  final String title, subtitle, status;

  @override
  Widget build(BuildContext context) => Card(
    color: const Color(0xFF23364A),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: const Color(0xFFFFA34D), size: 27),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: Colors.white70, height: 1.35)),
          const SizedBox(height: 8),
          Text(status, style: const TextStyle(color: Color(0xFFFFC078), fontSize: 12)),
        ])),
      ]),
    ),
  );
}
