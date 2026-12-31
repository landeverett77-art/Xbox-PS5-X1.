import 'package:flutter/material.dart';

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
                          onPressed: () {},
                          icon: const Icon(Icons.search, color: Colors.white),
                        ),
                        IconButton(
                          tooltip: 'Settings',
                          onPressed: () {},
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
                          onTap: () {},
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: _purple,
                          icon: Icons.sports_esports,
                          title: 'PlayStation',
                          subtitle: 'PS3 · PS5',
                          onTap: () {},
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: _green,
                          icon: Icons.gamepad,
                          title: 'Xbox',
                          subtitle: 'Xbox ecosystem',
                          onTap: () {},
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: _cyan,
                          icon: Icons.computer,
                          title: 'Windows',
                          subtitle: 'PC companion',
                          onTap: () {},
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
                          onTap: () {},
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: _orange,
                          icon: Icons.storage,
                          title: 'Library',
                          subtitle: 'Games & apps',
                          onTap: () {},
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: const Color(0xFF4D5968),
                          icon: Icons.cloud_download,
                          title: 'Downloads',
                          subtitle: 'Install queue',
                          onTap: () {},
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: const Color(0xFF8B315B),
                          icon: Icons.emoji_events,
                          title: 'Achievements',
                          subtitle: 'Trophies & gamerscore',
                          onTap: () {},
                        ),
                        _MetroTile(
                          width: tileWidth * 2 + gap,
                          height: tileWidth,
                          color: const Color(0xFF293B55),
                          icon: Icons.analytics,
                          title: 'System Monitor',
                          subtitle: 'Performance · connectivity · diagnostics',
                          onTap: () {},
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: const Color(0xFF246B64),
                          icon: Icons.people_alt,
                          title: 'Friends',
                          subtitle: 'Social activity',
                          onTap: () {},
                        ),
                        _MetroTile(
                          width: tileWidth,
                          height: tileWidth,
                          color: const Color(0xFF5C4A91),
                          icon: Icons.settings,
                          title: 'Settings',
                          subtitle: 'Preferences',
                          onTap: () {},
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
