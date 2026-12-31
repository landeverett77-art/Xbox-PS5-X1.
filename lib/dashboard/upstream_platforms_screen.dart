import 'package:flutter/material.dart';

/// Informational integration references. These screens do not install or run
/// upstream runtimes on this Android application.
class Fsr4LinuxHandheldScreen extends StatelessWidget {
  const Fsr4LinuxHandheldScreen({super.key});

  @override
  Widget build(BuildContext context) => const _ReferenceScreen(
        title: 'FSR4 Linux Handheld',
        subtitle: 'Optional graphics optimization · Linux gaming handhelds',
        color: Color(0xFF176B91),
        icon: Icons.speed,
        status: 'UPSTREAM REFERENCE · NOT AN ANDROID FEATURE',
        sections: [
          _ReferenceSection(
            title: 'What it does',
            bullets: [
              'Installer workflow for AMD FSR 4.1.2 INT8 Lite on supported Linux gaming handhelds.',
              'Uses OptiScaler with Proton to expose supported upscaling paths in compatible games.',
              'Upstream release v1.0.0; tested by its maintainer on ROG Xbox Ally X with Bazzite 44 and GE-Proton 11.',
            ],
          ),
          _ReferenceSection(
            title: 'Requirements and limits',
            bullets: [
              'AMD GPU with Mesa RADV, Proton 11+, Steam, and a game exposing a compatible DLSS, FSR, or XeSS option.',
              'Other RDNA 3 / 3.5 handhelds and other Linux distributions are not equally validated.',
              'This is not a universal FPS boost, Android graphics driver, Xbox console feature, or built-in app runtime.',
              'Avoid online games protected by anti-cheat: the upstream method uses DLL injection and may result in enforcement action.',
            ],
          ),
          _ReferenceSection(
            title: 'Integration boundary',
            bullets: [
              'Keep as an optional Linux-handheld companion/reference. Do not bundle upstream binaries or attempt to install them on Android.',
              'Installer scripts are MIT-licensed; bundled third-party components retain their own licenses.',
            ],
          ),
        ],
        sourceUrl:
            'https://github.com/aby11364/fsr4-linux-handheld/releases/tag/v1.0.0',
        sourceLabel: 'Official FSR4 Linux Handheld release v1.0.0',
      );
}

/// TrinityXSX is a PS5 homebrew compatibility runtime reference, not an
/// Android emulator or a native Xbox-console runtime.
class TrinityXSXScreen extends StatelessWidget {
  const TrinityXSXScreen({super.key});

  @override
  Widget build(BuildContext context) => const _ReferenceScreen(
        title: 'TrinityXSX',
        subtitle: 'PS5 homebrew · Xbox Series X|S GDK compatibility runtime',
        color: Color(0xFF315B9A),
        icon: Icons.developer_board,
        status: 'PS5-SIDE RUNTIME REFERENCE · NOT EMBEDDED',
        sections: [
          _ReferenceSection(
            title: 'What it does',
            bullets: [
              'Experimental PS5 homebrew compatibility runtime for selected Xbox Series X|S GDK software.',
              'Uses a Prospero-specific stack incorporating XCL, vkd3d-proton, DXVK, Wine and related components.',
              'Upstream release v0.3.1, published 2026-12-31.',
            ],
          ),
          _ReferenceSection(
            title: 'Platform requirements and limits',
            bullets: [
              'Runs in the upstream PS5 homebrew environment; it is not an Android emulator.',
              'Does not run as a native runtime on Xbox consoles and does not turn this app into an Xbox emulator.',
              'Compatibility is experimental and title-dependent. Do not promise that arbitrary GDK games will work.',
              'PS5 homebrew environment, compatible system setup and upstream tooling are separate prerequisites.',
            ],
          ),
          _ReferenceSection(
            title: 'Licensing and integration boundary',
            bullets: [
              'Keep the runtime isolated from the app, Original Xbox xemu integration, cloud streaming and PSN sign-in.',
              'Do not bundle PS5 system software, proprietary SDKs, or upstream binary packages.',
              'Review each dependency license before redistribution; the repository MIT license does not override third-party licenses, including GPL components.',
            ],
          ),
        ],
        sourceUrl:
            'https://github.com/grzegorz2047/TrinityXSX/releases/tag/v0.3.1',
        sourceLabel: 'Official TrinityXSX release v0.3.1',
      );
}

class _ReferenceScreen extends StatelessWidget {
  const _ReferenceScreen({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
    required this.status,
    required this.sections,
    required this.sourceUrl,
    required this.sourceLabel,
  });

  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final String status;
  final List<_ReferenceSection> sections;
  final String sourceUrl;
  final String sourceLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101820),
      appBar: AppBar(
        title: Text(title),
        backgroundColor: color,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            color: color,
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: 34),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(
                        color: Colors.white, fontSize: 21,
                        fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(subtitle, style: const TextStyle(
                        color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            color: const Color(0xFF263747),
            padding: const EdgeInsets.all(12),
            child: Text(status, style: const TextStyle(
              color: Color(0xFF8BD5FF), fontSize: 11,
              fontWeight: FontWeight.w700, letterSpacing: 1.1)),
          ),
          const SizedBox(height: 12),
          for (final section in sections) ...[
            Container(
              color: const Color(0xFF1D2B3A),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(section.title, style: const TextStyle(
                    color: Colors.white, fontSize: 17,
                    fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  for (final bullet in section.bullets)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ', style: TextStyle(color: Colors.white70)),
                          Expanded(child: Text(bullet, style: const TextStyle(
                            color: Colors.white70, height: 1.35))),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          Container(
            color: const Color(0xFF263747),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sourceLabel, style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                SelectableText(sourceUrl, style: const TextStyle(
                  color: Color(0xFF8BD5FF), height: 1.35)),
                const SizedBox(height: 8),
                const Text(
                  'Reference only. No download, installation, device detection, or runtime launch is performed here.',
                  style: TextStyle(color: Colors.white60, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferenceSection {
  const _ReferenceSection({required this.title, required this.bullets});

  final String title;
  final List<String> bullets;
}
