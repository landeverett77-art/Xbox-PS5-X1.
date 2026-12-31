import 'package:flutter/material.dart';

/// Informational integration references. These screens do not install or run
/// upstream runtimes on this Android application.
class Fsr4LinuxHandheldScreen extends StatelessWidget {
  const Fsr4LinuxHandheldScreen({super.key});

  @override
  Widget build(BuildContext context) => const _ReferenceScreen(
        title: 'Xbox Ally · FSR Upscaling',
        subtitle: 'Target: standard ROG Xbox Ally (2025) · RC73YA',
        color: Color(0xFF176B91),
        icon: Icons.speed,
        status: 'WINDOWS TARGET · LINUX SCRIPT IS A SEPARATE PATH',
        sections: [
          _ReferenceSection(
            title: 'Your handheld',
            bullets: [
              'The standard ROG Xbox Ally (RC73YA) uses the AMD Ryzen Z2 A processor with integrated RDNA 2 graphics.',
              'ASUS lists Windows 11 Home, 16GB LPDDR5-6400 memory and a 512GB PCIe 4.0 M.2 2280 SSD.',
              'Do not confuse this model with the higher-spec ROG Xbox Ally X, which uses a different processor and graphics configuration.',
            ],
          ),
          _ReferenceSection(
            title: 'Steam Input · Ally controller theme',
            bullets: [
              'The linked ROG Xbox Ally Steam Input project is a CSS Loader theme tested on the standard ROG Xbox Ally RC73YA with Bazzite Deck 45, InputPlumber 0.86.1, OpenGamepadUI 0.46.1 and a Bluetooth DualSense.',
              'It changes Steam UI presentation: shows an Ally controller diagram in the layout editor, maps the two rear-button visuals to M2/M1 instead of four Steam Deck paddle slots, and lets PlayStation prompts remain visible when navigating with a DualSense.',
              'It does not configure controller emulation, remap physical buttons, restore HHD, change physical shortcuts or modify in-game prompts. Steam must identify the built-in controller as ROG Xbox Ally for the theme selector to match.',
              'Requires Decky Loader and CSS Loader on the documented Bazzite setup. The project says to disable overlapping Handheld Controller Glyphs theme rules while keeping the package installed if desired.',
              'Upstream theme is based on Handheld Controller Glyphs v2.1 by victor-borges under MIT; preserve attribution and license notices for any asset/code reuse. This is a SteamOS/Bazzite reference, not a Windows driver or controller utility.',
            ],
          ),
          _ReferenceSection(
            title: 'FSR 4.1.2 support',
            bullets: [
              'AMD GPUOpen lists Ryzen Z2 A among processors supported by the lightweight INT8 model for FSR Upscaling 4.1.2.',
              'Use the AMD Windows driver/software path and compatible game integration for the Windows-based Ally. Performance and image quality depend on the game, driver and settings.',
              'FSR Upscaling is not a guaranteed system-wide FPS switch; supported games must expose a compatible integration path.',
            ],
          ),
          _ReferenceSection(
            title: 'Linux handheld project — separate option',
            bullets: [
              'The linked fsr4-linux-handheld project is an OptiScaler + Proton installer for Linux. Its documented test device is the ROG Xbox Ally X with Bazzite 44 and GE-Proton 11.',
              'That upstream test does not establish support for the standard Xbox Ally or its stock Windows installation. Do not run its Linux scripts on Windows.',
              'A Linux installation would need its own compatibility validation on the exact standard Ally model before we label it supported.',
              'The upstream DLL-injection workflow may conflict with anti-cheat and risk enforcement action. Avoid protected online games.',
            ],
          ),
          _ReferenceSection(
            title: 'Ally-Fix · SteamOS reference',
            bullets: [
              'Ally-Fix is a Decky Loader plugin for SteamOS. Its upstream verification is on the ROG Xbox Ally X (RC73XA); the author says the standard RC73YA is expected to share relevant drivers and InputPlumber configuration but has not been tested.',
              'Its fixes cover CPU boost/frequency caps, fan-curve recovery, gyro orientation, Steam gamepad capability and rear-button layout, grip-motor vibration, and optional enhanced vibration/rumble handling.',
              'These fixes depend on SteamOS-specific interfaces such as InputPlumber, sysfs, HID-BPF, Steam service configuration and an LD_PRELOAD shim. They are not Windows 11 utilities and must not be installed on the stock Windows Ally.',
              'Use the upstream project as a feature and troubleshooting reference only. Do not port its privileged kernel/controller operations into this app without a separate hardware-specific design, explicit user controls, rollback paths and validation.',
              'Upstream source: https://github.com/lonsdaleite/Ally-Fix · MIT license. Any reused code must retain its license notice and be reviewed independently of bundled binaries/dependencies.',
            ],
          ),
          _ReferenceSection(
            title: 'Integration boundary',
            bullets: [
              'This app records the hardware target and links to official AMD guidance; it does not install drivers, modify games, inject DLLs or tune the handheld.',
              'Keep Linux scripts and third-party binaries out of the Android app. Review component licenses before redistribution.',
            ],
          ),
        ],
        sourceUrl:
            'https://www.amd.com/en/products/graphics/technologies/fidelityfx/super-resolution.html',
        sourceLabel: 'AMD FSR requirements and supported hardware',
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


/// Controller experience guidance for the standard ROG Xbox Ally.
/// This is a reference UI: it does not inspect or remap physical hardware.
class AllyControllerExperienceScreen extends StatelessWidget {
  const AllyControllerExperienceScreen({super.key});

  @override
  Widget build(BuildContext context) => const _ReferenceScreen(
        title: 'Ally Controller Experience',
        subtitle: 'ROG Xbox Ally (2025) · RC73YA',
        color: Color(0xFF246B64),
        icon: Icons.gamepad,
        status: 'CONTROLLER GUIDANCE · NO HARDWARE CHANGES',
        sections: [
          _ReferenceSection(title: 'Controller identity', bullets: [
            'Use the built-in controller as the baseline device. This screen does not perform device discovery or claim that a controller is connected.',
            'For Steam Input layouts, confirm Steam identifies the integrated controller as ROG Xbox Ally before applying a device-specific layout or theme.',
            'Keep Bluetooth controller pairing separate from the built-in controller profile so each device can retain its own layout.',
          ]),
          _ReferenceSection(title: 'Rear buttons · M1 and M2', bullets: [
            'The standard Ally has two rear macro buttons, M1 and M2. Treat them as two distinct physical controls when configuring supported software.',
            'The Steam Input theme changes the layout-editor illustration to show M1/M2. It does not assign actions to either button or change physical shortcuts.',
            'Review each game profile after changing a rear-button assignment; avoid duplicate actions that could trigger unintended inputs.',
          ]),
          _ReferenceSection(title: 'DualSense glyph preference', bullets: [
            'A paired DualSense can use PlayStation-style prompt glyphs in software that supports them. Prompt appearance is controlled by the game or input layer, not by this reference screen.',
            'The upstream Ally CSS theme can keep PlayStation navigation glyphs visible in Steam UI on its documented Bazzite setup. It does not force PlayStation prompts inside games.',
            'If prompts do not match the controller, check the game input setting and Steam Input configuration independently.',
          ]),
          _ReferenceSection(title: 'Operating-system boundary', bullets: [
            'Windows 11 is the standard RC73YA target. The linked wartorias theme and Ally-Fix projects document SteamOS/Bazzite workflows and are not Windows drivers.',
            'Do not install Decky Loader plugins, Linux scripts, sysfs changes or HID-BPF components into the Windows installation.',
            'No controller remapping, firmware update, driver installation or privileged operation is performed by this app.',
          ]),
          _ReferenceSection(title: 'Safe setup checklist', bullets: [
            'Record the current controller layout before making changes.',
            'Change one mapping at a time and test it in a non-competitive/offline context.',
            'Keep a known-good default layout so changes can be reverted quickly.',
            'Recheck layouts after Steam or controller firmware updates because device identifiers and UI selectors can change.',
          ]),
        ],
        sourceUrl: 'https://github.com/wartorias/rog-xbox-ally-steam-input',
        sourceLabel: 'ROG Xbox Ally Steam Input theme · upstream reference',
      );
}
