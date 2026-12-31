import 'package:flutter/material.dart';

/// Original Xbox emulator integration landing page.
///
/// This is the Flutter-side module boundary. The xemu runtime, firmware file
/// import, and game launch pipeline are intentionally not represented as ready
/// until their Android/native adapters have been integrated and tested.
class OriginalXboxScreen extends StatelessWidget {
  const OriginalXboxScreen({super.key});

  static const _background = Color(0xFF101820);
  static const _panel = Color(0xFF1D2B3A);
  static const _accent = Color(0xFF168B48);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text('Original Xbox'),
        backgroundColor: _background,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF168B48), Color(0xFF075A38)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.sports_esports, color: Colors.white, size: 38),
                SizedBox(height: 16),
                Text(
                  'Original Xbox',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'xemu-based emulator integration',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _StatusCard(
            icon: Icons.construction,
            title: 'Integration in progress',
            description:
                'The dashboard module is in place. The Android xemu runtime, '
                'firmware import, game library, and launch lifecycle still '
                'need to be connected and validated.',
            color: Colors.amber,
          ),
          const SizedBox(height: 12),
          const Text(
            'Device requirements',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          const _InfoRow(
            icon: Icons.memory,
            title: '64-bit ARM device',
            detail: 'arm64-v8a Android target',
          ),
          const _InfoRow(
            icon: Icons.videogame_asset,
            title: 'Vulkan-capable GPU',
            detail: 'Required by the upstream X1-BOX Android project',
          ),
          const _InfoRow(
            icon: Icons.storage,
            title: 'Adequate memory',
            detail: '8 GB RAM or more is recommended upstream',
          ),
          const SizedBox(height: 18),
          const Text(
            'Your own Xbox files',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          const _InfoRow(
            icon: Icons.security,
            title: 'MCPX boot ROM',
            detail: 'Must be supplied by the user',
          ),
          const _InfoRow(
            icon: Icons.memory,
            title: 'Flash ROM / BIOS',
            detail: 'Must be supplied by the user',
          ),
          const _InfoRow(
            icon: Icons.disc_full,
            title: 'Xbox hard disk image and games',
            detail: 'Use files you are legally entitled to use',
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            color: _panel,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Upstream project',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8),
                SelectableText(
                  'https://github.com/WinDroidEmulation/X1-BOX',
                  style: TextStyle(color: Color(0xFF70C7FF)),
                ),
                SizedBox(height: 8),
                Text(
                  'X1-BOX is based on xemu/QEMU. Any direct code integration '
                  'must preserve applicable GPL-2.0 and component-license '
                  'notices and source-distribution obligations.',
                  style: TextStyle(color: Colors.white70, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: null,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Emulator runtime not connected yet'),
            style: FilledButton.styleFrom(
              backgroundColor: _accent,
              disabledBackgroundColor: _panel,
              disabledForegroundColor: Colors.white70,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: const Color(0xFF1D2B3A),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.white70,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: const Color(0xFF70C7FF)),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: Text(
        detail,
        style: const TextStyle(color: Colors.white60),
      ),
    );
  }
}
