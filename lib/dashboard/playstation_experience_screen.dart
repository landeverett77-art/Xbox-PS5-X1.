import 'package:flutter/material.dart';

/// PlayStation generation selector and visual dashboard preview.
class PlayStationExperienceScreen extends StatefulWidget {
  const PlayStationExperienceScreen({super.key});
  @override
  State<PlayStationExperienceScreen> createState() => _PlayStationExperienceScreenState();
}

class _PlayStationExperienceScreenState extends State<PlayStationExperienceScreen> {
  int generation = 0;
  int game = 0;
  static const names = ['PlayStation 5', 'PlayStation 4', 'PlayStation 3'];
  static const hardware = ['Zen 2 · RDNA 2 · High-speed SSD', 'Jaguar · GCN · Unified memory', 'Cell Broadband Engine · RSX'];
  static const games = [
    ['Astro Bot', 'Gran Turismo 7', 'Returnal', 'Demon’s Souls'],
    ['Ghost of Tsushima', 'Horizon Zero Dawn', 'Bloodborne', 'Days Gone'],
    ['The Last of Us', 'Uncharted 2', 'MotorStorm', 'LittleBigPlanet'],
  ];
  static const accents = [Color(0xFF55B9FF), Color(0xFF2589E8), Color(0xFF8A9DBD)];

  @override
  Widget build(BuildContext context) {
    final accent = accents[generation];
    return Scaffold(
      backgroundColor: const Color(0xFF070D19),
      body: SafeArea(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color.lerp(const Color(0xFF101B31), accent, .2)!, const Color(0xFF070D19)],
            ),
          ),
          child: CustomScrollView(slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(22),
              sliver: SliverToBoxAdapter(
                child: Row(children: [
                  const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('PLAYSTATION', style: TextStyle(color: Colors.white70, fontSize: 10, letterSpacing: 3)),
                    SizedBox(height: 5),
                    Text('Game space', style: TextStyle(color: Colors.white, fontSize: 29, fontWeight: FontWeight.w300)),
                  ])),
                  CircleAvatar(backgroundColor: accent.withValues(alpha: .2), child: Icon(Icons.person_outline, color: accent)),
                ]),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              sliver: SliverToBoxAdapter(
                child: Row(children: [
                  for (var i = 0; i < names.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(child: InkWell(
                      onTap: () => setState(() { generation = i; game = 0; }),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: generation == i ? accents[i].withValues(alpha: .2) : Colors.white.withValues(alpha: .05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: generation == i ? accents[i] : Colors.white12),
                        ),
                        child: Center(child: Text('PS' + (5 - i * 1).toString(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                      ),
                    )),
                  ],
                ]),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(22),
              sliver: SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: accent.withValues(alpha: .45)),
                    gradient: LinearGradient(colors: [accent.withValues(alpha: .28), const Color(0xFF15233A)]),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(Icons.sports_esports, color: accent, size: 38),
                    const SizedBox(height: 18),
                    Text(names[generation], style: const TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w300)),
                    const SizedBox(height: 8),
                    Text(hardware[generation], style: TextStyle(color: accent, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    const Text('Generation-specific console profile and dashboard presentation.', style: TextStyle(color: Colors.white70, height: 1.4)),
                  ]),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
              sliver: SliverToBoxAdapter(child: Text('Your games', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w300))),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 174,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  scrollDirection: Axis.horizontal,
                  itemCount: games[generation].length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) => SizedBox(
                    width: 132,
                    child: InkWell(
                      onTap: () => setState(() => game = index),
                      borderRadius: BorderRadius.circular(15),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: game == index ? accent : Colors.white12, width: game == index ? 2 : 1),
                          color: const Color(0xFF1B3555),
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Expanded(child: Center(child: Icon(Icons.videogame_asset_outlined, color: accent, size: 42))),
                          Text(games[generation][index], maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(22),
              sliver: SliverToBoxAdapter(
                child: Row(children: [
                  Expanded(child: _PlayStationAction(icon: Icons.emoji_events_outlined, title: 'Trophies', color: accent, onTap: () => _showInfo(context, 'Trophies', 'Trophy sync requires an authorized account integration. Live data is not connected.'))),
                  const SizedBox(width: 12),
                  Expanded(child: _PlayStationAction(icon: Icons.people_outline, title: 'Friends', color: accent, onTap: () => _showInfo(context, 'Friends', 'Friend presence requires an authorized account connection.'))),
                ]),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
              sliver: SliverToBoxAdapter(
                child: const Text('Design preview · Game titles are sample content. Console discovery, sign-in, library data and trophies are not connected.', style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.45)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  void _showInfo(BuildContext context, String title, String message) {
    showDialog<void>(context: context, builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
    ));
  }
}

class _PlayStationAction extends StatelessWidget {
  const _PlayStationAction({required this.icon, required this.title, required this.color, required this.onTap});
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: .06),
    borderRadius: BorderRadius.circular(14),
    child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14),
      child: Padding(padding: const EdgeInsets.all(15), child: Row(children: [
        Icon(icon, color: color), const SizedBox(width: 9),
        Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ]))),
  );
}
