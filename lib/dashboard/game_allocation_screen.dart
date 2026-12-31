import 'package:flutter/material.dart';

/// Interactive planning controls for game storage and resource priorities.
/// Values are user-selected targets, not readings or changes to console hardware.
class GameAllocationScreen extends StatefulWidget {
  const GameAllocationScreen({super.key});

  @override
  State<GameAllocationScreen> createState() => _GameAllocationScreenState();
}

class _GameAllocationScreenState extends State<GameAllocationScreen> {
  double _gameStorage = 75;
  double _reserve = 15;
  double _performancePriority = 80;
  double _installPriority = 70;

  double get _captureStorage => 100 - _gameStorage - _reserve;

  @override
  Widget build(BuildContext context) {
    final capture = _captureStorage.clamp(0, 100).toDouble();
    return Scaffold(
      backgroundColor: const Color(0xFF101820),
      appBar: AppBar(
        backgroundColor: const Color(0xFFB44716),
        foregroundColor: Colors.white,
        title: const Text('Game Allocation'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('GAME-FIRST RESOURCE PLANNER',
            style: TextStyle(color: Color(0xFFFFB38A), letterSpacing: 1.6,
              fontSize: 11, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text('Set the balance for your gaming workflow.',
            style: TextStyle(color: Colors.white, fontSize: 23,
              fontWeight: FontWeight.w300)),
          const SizedBox(height: 8),
          const Text(
            'These are planning targets. Live storage detection and system-level '
            'resource control will be connected through the platform adapters.',
            style: TextStyle(color: Colors.white70, height: 1.4)),
          const SizedBox(height: 22),
          _AllocationCard(
            title: 'Storage distribution',
            description: 'Choose how planned storage is divided.',
            child: Column(
              children: [
                _PercentSlider(
                  title: 'Installed games',
                  value: _gameStorage,
                  min: 40,
                  max: 90,
                  color: const Color(0xFF168B48),
                  onChanged: (value) => setState(() {
                    _gameStorage = value.clamp(40, 100 - _reserve - 5).toDouble();
                  }),
                ),
                _PercentSlider(
                  title: 'Free reserve',
                  value: _reserve,
                  min: 5,
                  max: 30,
                  color: const Color(0xFF0878D1),
                  onChanged: (value) => setState(() {
                    _reserve = value.clamp(5, 95 - _gameStorage).toDouble();
                  }),
                ),
                _AllocationBar(
                  game: _gameStorage,
                  reserve: _reserve,
                  capture: capture,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _Legend(color: const Color(0xFF168B48), label: 'Games ${_gameStorage.round()}%'),
                    _Legend(color: const Color(0xFF0878D1), label: 'Reserve ${_reserve.round()}%'),
                    _Legend(color: const Color(0xFFE87518), label: 'Captures ${capture.round()}%'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _AllocationCard(
            title: 'Performance priorities',
            description: 'Set the intended balance for the scheduler.',
            child: Column(
              children: [
                _PercentSlider(
                  title: 'Game performance priority',
                  value: _performancePriority,
                  min: 20,
                  max: 100,
                  color: const Color(0xFFB44716),
                  onChanged: (value) => setState(() => _performancePriority = value),
                ),
                _PercentSlider(
                  title: 'Install and background task priority',
                  value: _installPriority,
                  min: 0,
                  max: 100,
                  color: const Color(0xFF7137A8),
                  onChanged: (value) => setState(() => _installPriority = value),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _AllocationCard(
            title: 'Workflow branches',
            description: 'Choose the next game-management workflow.',
            child: Column(
              children: [
                _WorkflowRow(
                  icon: Icons.sports_esports,
                  title: 'Game library',
                  detail: 'Catalog, platform and compatibility',
                  onTap: () => _openWorkflow(context, 'Game Library'),
                ),
                _WorkflowRow(
                  icon: Icons.download,
                  title: 'Install queue',
                  detail: 'Order installs and updates',
                  onTap: () => _openWorkflow(context, 'Install Queue'),
                ),
                _WorkflowRow(
                  icon: Icons.speed,
                  title: 'Performance profile',
                  detail: 'Review target scheduling priorities',
                  onTap: () => _openWorkflow(context, 'Performance Profile'),
                ),
                _WorkflowRow(
                  icon: Icons.share,
                  title: 'Sharing',
                  detail: 'Secondary workflow · captures and sharing',
                  onTap: () => _openWorkflow(context, 'Sharing'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text(
                'Allocation targets are active in this planner; hardware integration is not connected yet.')),
            ),
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Apply planner targets'),
          ),
        ],
      ),
    );
  }

  void _openWorkflow(BuildContext context, String title) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => _WorkflowPlaceholder(title: title),
    ));
  }
}

class _AllocationCard extends StatelessWidget {
  const _AllocationCard({required this.title, required this.description, required this.child});
  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: const BoxDecoration(color: Color(0xFF1D2B3A)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: Colors.white, fontSize: 18,
        fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Text(description, style: const TextStyle(color: Colors.white70)),
      const SizedBox(height: 14),
      child,
    ]),
  );
}

class _PercentSlider extends StatelessWidget {
  const _PercentSlider({required this.title, required this.value,
    required this.min, required this.max, required this.color, required this.onChanged});
  final String title;
  final double value, min, max;
  final Color color;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      Expanded(child: Text(title, style: const TextStyle(color: Colors.white))),
      Text('${value.round()}%', style: const TextStyle(color: Colors.white,
        fontWeight: FontWeight.bold, fontFeatures: [])),
    ]),
    Slider(value: value.clamp(min, max).toDouble(), min: min, max: max,
      activeColor: color, onChanged: onChanged),
  ]);
}

class _AllocationBar extends StatelessWidget {
  const _AllocationBar({required this.game, required this.reserve, required this.capture});
  final double game, reserve, capture;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(5),
    child: SizedBox(height: 16, child: Row(children: [
      Expanded(flex: game.round(), child: Container(color: const Color(0xFF168B48))),
      Expanded(flex: reserve.round(), child: Container(color: const Color(0xFF0878D1))),
      Expanded(flex: capture.round().clamp(1, 100).toInt(), child: Container(color: const Color(0xFFE87518))),
    ])),
  );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(children: [
    Container(width: 8, height: 8, color: color),
    const SizedBox(width: 4),
    Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
  ]);
}

class _WorkflowRow extends StatelessWidget {
  const _WorkflowRow({required this.icon, required this.title,
    required this.detail, required this.onTap});
  final IconData icon;
  final String title, detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: const Color(0xFFFFB38A)),
    title: Text(title, style: const TextStyle(color: Colors.white)),
    subtitle: Text(detail, style: const TextStyle(color: Colors.white60)),
    trailing: const Icon(Icons.chevron_right, color: Colors.white54),
    onTap: onTap,
  );
}

class _WorkflowPlaceholder extends StatelessWidget {
  const _WorkflowPlaceholder({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF101820),
    appBar: AppBar(title: Text(title)),
    body: Center(child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text('$title workflow selected. Its platform data adapter is the next integration step.',
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 18)),
    )),
  );
}
