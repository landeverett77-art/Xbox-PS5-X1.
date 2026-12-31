import 'package:flutter/material.dart';
import 'game_allocation_screen.dart';
import 'console_platforms_screen.dart';
import 'playstation_experience_screen.dart';
import 'pspad_settings_screen.dart';
import 'original_xbox_screen.dart';
import 'cloud_gaming_screen.dart';
import 'upstream_platforms_screen.dart';
import 'pspad_controller_diagnostics_screen.dart';

/// A tile-first dashboard inspired by the Windows 8 Start screen:
/// flat color fields, crisp typography, grouped live tiles and a responsive grid.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, this.onEngineTap});

  final VoidCallback? onEngineTap;

  static const _blue = Color(0xFF0878D1);
  static const _deepBlue = Color(0xFF063A91);
  static const _cyan = Color(0xFF00A7C7);
  static const _purple = Color(0xFF7137A8);
  static const _green = Color(0xFF168B48);
  static const _orange = Color(0xFFE87518);

  void _openSection(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _DashboardSectionScreen(
          title: title,
          subtitle: subtitle,
          icon: icon,
          color: color,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101820),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            final columns = constraints.maxWidth >= 1200
                ? 6
                : constraints.maxWidth >= 760
                    ? 4
                    : constraints.maxWidth >= 480
                        ? 3
                        : 2;
            const gap = 8.0;
            final tileWidth =
                (constraints.maxWidth - (columns - 1) * gap - 32) / columns;

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 22, 24, 12),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Start', style: TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.w300,
                                letterSpacing: .2,
                              )),
                              SizedBox(height: 5),
                              Text('XBOX · PLAYSTATION · PC',
                                style: TextStyle(color: Colors.white60,
                                  fontSize: 11, letterSpacing: 2.1)),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Search',
                          onPressed: () async {
                            final selected = await showSearch<String>(
                              context: context,
                              delegate: _DashboardSearchDelegate(),
                            );
                            if (selected != null && context.mounted) {
                              _openSection(
                                context,
                                title: selected,
                                subtitle: 'Dashboard search result',
                                icon: Icons.search,
                                color: _blue,
                              );
                            }
                          },
                          icon: const Icon(Icons.search, color: Colors.white),
                        ),
                        IconButton(
                          tooltip: 'Settings',
                          onPressed: () => _openSection(
                            context,
                            title: 'Settings',
                            subtitle: 'Dashboard preferences and controls',
                            icon: Icons.settings,
                            color: _purple,
                          ),
                          icon: const Icon(Icons.settings, color: Colors.white),
                        ),
                        const SizedBox(width: 6),
                        const CircleAvatar(
                          radius: 17,
                          backgroundColor: _blue,
                          child: Icon(Icons.person, color: Colors.white, size: 19),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 30),
                  sliver: SliverToBoxAdapter(
                    child: Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        _MetroTile(
                          width: tileWidth * 2 + gap,
                          height: tileWidth + gap,
                          color: _blue,
                          icon: Icons.dashboard_customize,
                          title: 'Console Hub',
                          subtitle: 'Your gaming systems',
                          featured: true,
                          onTap: () => _openSection(
                            context,
                            title: 'Console Hub',
                            subtitle: 'Your gaming systems',
                            icon: Icons.dashboard_customize,
                            color: _blue,
                          ),
                        ),
                        _MetroTile(
                          width: tileWidth * 2 + gap,
                          height: tileWidth,
                          color: const Color(0xFFB44716),
                          icon: Icons.tune,
                          title: 'Game Allocation',
                          subtitle: 'Storage · install priority · performance budget',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const GameAllocationScreen(),
                            ),
                          ),
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: const Color(0xFF174D77),
                          icon: Icons.gamepad,
                          title: 'PSPad',
                          subtitle: 'Controller mapping · analog settings',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const PspadSettingsScreen(),
                            ),
                          ),
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: const Color(0xFF245B73),
                          icon: Icons.gamepad,
                          title: 'Controller Diagnostics',
                          subtitle: 'Android · live input · device IDs',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  const PspadControllerDiagnosticsScreen(),
                            ),
                          ),
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: _purple,
                          icon: Icons.sports_esports,
                          title: 'PlayStation',
                          subtitle: 'PS3 · PS4 · PS5',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const PlayStationExperienceScreen(),
                            ),
                          ),
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: _green,
                          icon: Icons.gamepad,
                          title: 'Xbox One',
                          subtitle: 'Jaguar · GCN · ESRAM',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ConsolePlatformsScreen(),
                            ),
                          ),
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: const Color(0xFF0B6E39),
                          icon: Icons.cloud_queue,
                          title: 'Cloud Gaming',
                          subtitle: 'Xbox Cloud · Remote Play',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const CloudGamingScreen(),
                            ),
                          ),
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: const Color(0xFF168B48),
                          icon: Icons.sports_esports,
                          title: 'Original Xbox',
                          subtitle: 'xemu · classic Xbox library',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const OriginalXboxScreen(),
                            ),
                          ),
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: const Color(0xFF176B91),
                          icon: Icons.speed,
                          title: 'FSR4 Handheld',
                          subtitle: 'Linux · AMD upscaling reference',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const Fsr4LinuxHandheldScreen(),
                            ),
                          ),
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: const Color(0xFF315B9A),
                          icon: Icons.developer_board,
                          title: 'TrinityXSX',
                          subtitle: 'PS5 · GDK compatibility reference',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const TrinityXSXScreen(),
                            ),
                          ),
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: const Color(0xFF246B64),
                          icon: Icons.gamepad,
                          title: 'Ally Controller',
                          subtitle: 'M1/M2 · Steam Input · DualSense',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  const AllyControllerExperienceScreen(),
                            ),
                          ),
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: _cyan,
                          icon: Icons.computer,
                          title: 'Windows',
                          subtitle: 'PC companion',
                          onTap: () => _openSection(
                            context,
                            title: 'Windows',
                            subtitle: 'PC companion',
                            icon: Icons.computer,
                            color: _cyan,
                          ),
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: _deepBlue,
                          icon: Icons.memory,
                          title: 'Native Engine',
                          subtitle: 'C++ core status',
                          onTap: onEngineTap ?? () {},
                        ),
                        _MetroTile(
                          width: tileWidth * 2 + gap,
                          height: tileWidth,
                          color: const Color(0xFF174D77),
                          icon: Icons.sync_alt,
                          title: 'Interconnect Lab',
                          subtitle: 'DMA · shared memory · event pipeline',
                          onTap: () => _openSection(
                            context,
                            title: 'Interconnect Lab',
                            subtitle: 'DMA · shared memory · event pipeline',
                            icon: Icons.sync_alt,
                            color: Color(0xFF174D77),
                          ),
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: _orange,
                          icon: Icons.storage,
                          title: 'Library',
                          subtitle: 'Games & apps',
                          onTap: () => _openSection(
                            context,
                            title: 'Library',
                            subtitle: 'Games & apps',
                            icon: Icons.storage,
                            color: _orange,
                          ),
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: const Color(0xFF4D5968),
                          icon: Icons.cloud_download,
                          title: 'Downloads',
                          subtitle: 'Install queue',
                          onTap: () => _openSection(
                            context,
                            title: 'Downloads',
                            subtitle: 'Install queue',
                            icon: Icons.cloud_download,
                            color: Color(0xFF4D5968),
                          ),
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: const Color(0xFF8B315B),
                          icon: Icons.emoji_events,
                          title: 'Achievements',
                          subtitle: 'Trophies & gamerscore',
                          onTap: () => _openSection(
                            context,
                            title: 'Achievements',
                            subtitle: 'Trophies & gamerscore',
                            icon: Icons.emoji_events,
                            color: Color(0xFF8B315B),
                          ),
                        ),
                        _MetroTile(
                          width: tileWidth * 2 + gap,
                          height: tileWidth,
                          color: const Color(0xFF293B55),
                          icon: Icons.analytics,
                          title: 'System Monitor',
                          subtitle: 'Performance · connectivity · diagnostics',
                          onTap: () => _openSection(
                            context,
                            title: 'System Monitor',
                            subtitle: 'Performance · connectivity · diagnostics',
                            icon: Icons.analytics,
                            color: Color(0xFF293B55),
                          ),
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: const Color(0xFF246B64),
                          icon: Icons.people_alt,
                          title: 'Friends',
                          subtitle: 'Social activity',
                          onTap: () => _openSection(
                            context,
                            title: 'Friends',
                            subtitle: 'Social activity',
                            icon: Icons.people_alt,
                            color: Color(0xFF246B64),
                          ),
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: const Color(0xFF5C4A91),
                          icon: Icons.settings,
                          title: 'Settings',
                          subtitle: 'Preferences',
                          onTap: () => _openSection(
                            context,
                            title: 'Settings',
                            subtitle: 'Preferences',
                            icon: Icons.settings,
                            color: Color(0xFF5C4A91),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text('Recently used',
                            style: TextStyle(color: Colors.white,
                              fontSize: 19, fontWeight: FontWeight.w300)),
                        ),
                        Text(wide ? 'ALL SYSTEMS' : 'OVERVIEW',
                          style: const TextStyle(color: Colors.white54,
                            fontSize: 10, letterSpacing: 1.8)),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 30),
                  sliver: SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      color: const Color(0xFF1D2B3A),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline, color: Color(0xFF4CB7FF)),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Dashboard foundation · Tile navigation is ready for live console, library and engine data.',
                              style: TextStyle(color: Colors.white70, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MetroTile extends StatelessWidget {
  const _MetroTile({
    required this.width,
    required this.height,
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.featured = false,
  });

  final double width;
  final double height;
  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final titleStyle = TextStyle(
      color: Colors.white,
      fontSize: featured ? 23 : 17,
      height: 1.12,
      fontWeight: FontWeight.w600,
      letterSpacing: .1,
      shadows: const [
        Shadow(color: Color(0x66000000), blurRadius: 4, offset: Offset(0, 1)),
      ],
    );
    final subtitleStyle = TextStyle(
      color: Colors.white,
      fontSize: featured ? 14 : 12,
      height: 1.2,
      fontWeight: FontWeight.w400,
      shadows: const [
        Shadow(color: Color(0x66000000), blurRadius: 3, offset: Offset(0, 1)),
      ],
    );

    return SizedBox(
      width: width,
      height: height,
      child: Semantics(
        button: true,
        label: '$title. $subtitle',
        child: Material(
          color: color,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                featured ? 20 : 16,
                featured ? 18 : 14,
                featured ? 20 : 16,
                featured ? 18 : 14,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, color: Colors.white,
                        size: featured ? 44 : 32),
                      const Spacer(),
                      Icon(Icons.open_in_new,
                        color: Colors.white.withValues(alpha: .72),
                        size: 15),
                    ],
                  ),
                  const Spacer(),
                  // Every tile reserves the same label area and shares the
                  // same left edge, so the panels read as aligned navigation tabs.
                  SizedBox(
                    height: featured ? 66 : 58,
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.left,
                          style: titleStyle,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.left,
                          style: subtitleStyle,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}


class _DashboardSectionScreen extends StatelessWidget {
  const _DashboardSectionScreen({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101820),
      appBar: AppBar(
        backgroundColor: color,
        foregroundColor: Colors.white,
        title: Text(title),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: color,
                  child: Icon(icon, color: Colors.white, size: 42),
                ),
                const SizedBox(height: 22),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 15),
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  color: const Color(0xFF1D2B3A),
                  child: const Text(
                    'Navigation is connected. This section is a foundation for its live console data and controls; no device connection or account data is claimed yet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, height: 1.45),
                  ),
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Back to Start'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


class _DashboardSearchDelegate extends SearchDelegate<String> {
  static const _sections = <String>[
    'Console Hub',
    'PlayStation',
    'Xbox',
    'Original Xbox',
    'Cloud Gaming',
    'Windows',
    'Native Engine',
    'Interconnect Lab',
    'Library',
    'Downloads',
    'Achievements',
    'System Monitor',
    'Friends',
    'Settings',
  ];

  @override
  String get searchFieldLabel => 'Find a dashboard section';

  @override
  List<Widget> buildActions(BuildContext context) => [
        IconButton(
          tooltip: 'Clear search',
          onPressed: () => query = '',
          icon: const Icon(Icons.clear),
        ),
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        tooltip: 'Back',
        onPressed: () => close(context, ''),
        icon: const Icon(Icons.arrow_back),
      );

  @override
  Widget buildResults(BuildContext context) => _buildMatches(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildMatches(context);

  Widget _buildMatches(BuildContext context) {
    final matches = _sections
        .where((section) => section.toLowerCase().contains(query.toLowerCase()))
        .toList(growable: false);
    if (matches.isEmpty) {
      return const Center(child: Text('No matching sections'));
    }
    return ListView.separated(
      itemCount: matches.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final section = matches[index];
        return ListTile(
          leading: const Icon(Icons.dashboard_customize),
          title: Text(section),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => close(context, section),
        );
      },
    );
  }
}
