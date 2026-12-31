import 'package:material_ui/material_ui.dart';

/// Generation-aware console selector. Profiles describe hardware families;
/// they do not imply a live console connection or a loaded vendor SDK.
class ConsolePlatformsScreen extends StatelessWidget {
  const ConsolePlatformsScreen({super.key});

  static const _platforms = <_ConsoleProfile>[
    _ConsoleProfile(
      name: 'PlayStation 3',
      generation: 'Cell Broadband Engine · RSX',
      color: Color(0xFF315A9B),
      icon: Icons.memory,
      capabilities: [
        'PPU / SPU compute and explicit DMA workflows',
        'RSX graphics through the GCM-era platform stack',
        'PSP ecosystem: supported Remote Play, second-screen and content-transfer workflows',
      ],
      sdk: 'Sony PS3 SDK / Cell toolchain required',
    ),
    _ConsoleProfile(
      name: 'PlayStation 4',
      generation: 'AMD Jaguar · GCN',
      color: Color(0xFF176E9E),
      icon: Icons.sports_esports,
      capabilities: [
        'x86-64 Jaguar CPU architecture',
        'AMD GCN graphics and unified system memory',
        'Generation-specific game, graphics and storage adapter',
      ],
      sdk: 'Authorized Sony PS4 SDK required',
    ),
    _ConsoleProfile(
      name: 'PlayStation 5',
      generation: 'AMD Zen 2 · RDNA 2',
      color: Color(0xFF267E9A),
      icon: Icons.gamepad,
      capabilities: [
        'Zen 2 CPU and RDNA 2 graphics architecture',
        'Custom SSD I/O and hardware decompression',
        'Tempest 3D audio and ray-tracing capabilities',
        'PS Remote Play workflow; no native PSP-host integration',
      ],
      sdk: 'Prospero SDK and authorized Sony toolchain required',
    ),
    _ConsoleProfile(
      name: 'Xbox One',
      generation: 'AMD Jaguar · GCN',
      color: Color(0xFF168B48),
      icon: Icons.videogame_asset,
      capabilities: [
        'x86-64 AMD Jaguar CPU architecture',
        'AMD GCN graphics with generation-specific memory layout',
        'ESRAM-aware resource planning on applicable Xbox One models',
        'Direct3D 11.x-era graphics and Xbox platform services',
      ],
      sdk: 'Authorized Microsoft GDK / platform access required',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101820),
      appBar: AppBar(
        title: const Text('Console generations'),
        backgroundColor: const Color(0xFF263D57),
        foregroundColor: Colors.white,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _platforms.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final platform = _platforms[index];
          return Container(
            decoration: BoxDecoration(color: platform.color),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(platform.icon, color: Colors.white, size: 30),
                  const SizedBox(width: 12),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(platform.name, style: const TextStyle(
                        color: Colors.white, fontSize: 20,
                        fontWeight: FontWeight.w600)),
                      Text(platform.generation, style: const TextStyle(
                        color: Colors.white70, fontSize: 12)),
                    ],
                  )),
                ]),
                const SizedBox(height: 14),
                for (final capability in platform.capabilities)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(color: Colors.white)),
                        Expanded(child: Text(capability, style: const TextStyle(
                          color: Colors.white, height: 1.3))),
                      ],
                    ),
                  ),
                const Divider(color: Colors.white30, height: 18),
                Text(platform.sdk, style: const TextStyle(
                  color: Colors.white70, fontSize: 12,
                  fontStyle: FontStyle.italic)),
                const SizedBox(height: 6),
                const Text('Profile only · live hardware connection not yet enabled',
                  style: TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ConsoleProfile {
  const _ConsoleProfile({
    required this.name,
    required this.generation,
    required this.color,
    required this.icon,
    required this.capabilities,
    required this.sdk,
  });

  final String name;
  final String generation;
  final Color color;
  final IconData icon;
  final List<String> capabilities;
  final String sdk;
}
