import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Launches PSBox as a separate Android companion app.
///
/// Streaming, Microsoft sign-in, and Remote Play remain inside PSBox. This
/// dashboard never receives or stores PSBox credentials or session tokens.
class CloudGamingScreen extends StatefulWidget {
  const CloudGamingScreen({super.key});

  @override
  State<CloudGamingScreen> createState() => _CloudGamingScreenState();
}

class _CloudGamingScreenState extends State<CloudGamingScreen> {
  static const _channel = MethodChannel('com.example.app/engine_platform');
  static const _releaseUrl =
      'https://github.com/RafaelNGP/psbox-cloud-gaming/releases/latest';

  bool _busy = false;

  Future<void> _launchPsBox() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _channel.invokeMethod<void>('launchPsBox');
    } on PlatformException catch (error) {
      if (!mounted) return;
      final message = error.code == 'PSBOX_NOT_INSTALLED'
          ? 'PSBox is not installed. Open the official release page to get it.'
          : 'Could not open PSBox: ${error.message ?? error.code}';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } on MissingPluginException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PSBox launch support is not available in this build.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openReleasePage() async {
    try {
      await _channel.invokeMethod<void>('openPsBoxRelease');
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open release page: ${error.message}')),
      );
    } on MissingPluginException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(_releaseUrl)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101820),
      appBar: AppBar(
        title: const Text('Cloud Gaming'),
        backgroundColor: const Color(0xFF101820),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF107C10), Color(0xFF075A38)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.cloud_queue, color: Colors.white, size: 38),
                SizedBox(height: 14),
                Text(
                  'PSBox Cloud Gaming',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Xbox Cloud Gaming, Xbox Remote Play, and GeForce NOW',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _InfoPanel(
            icon: Icons.info_outline,
            title: 'Companion app integration',
            body:
                'PSBox runs as its own Android app. This dashboard can launch '
                'it, but streaming, Microsoft sign-in, and session controls '
                'remain inside PSBox. No credentials or tokens are shared '
                'with this app.',
          ),
          const SizedBox(height: 14),
          const Text(
            'Latest upstream release',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const _InfoRow(
            icon: Icons.new_releases,
            title: 'PSBox v2.0.2',
            detail: 'Released December 30, 2026',
          ),
          const _InfoRow(
            icon: Icons.android,
            title: 'Android package',
            detail:
                'The v2.0.2 source includes Android updates; the signed APK '
                'attached to this release is v2.0.1.',
          ),
          const _InfoRow(
            icon: Icons.tune,
            title: 'Streaming controls',
            detail:
                'Best (Auto) resolution, live resolution switching, and '
                '1–75 Mbps bitrate control and optional GeForce NOW support are documented upstream.',
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _busy ? null : _launchPsBox,
            icon: const Icon(Icons.open_in_new),
            label: Text(_busy ? 'Opening PSBox…' : 'Launch installed PSBox'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF168B48),
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _openReleasePage,
            icon: const Icon(Icons.download),
            label: const Text('Open official releases'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white38),
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
          const SizedBox(height: 18),
          const _InfoPanel(
            icon: Icons.gpp_good_outlined,
            title: 'Separate account and session boundary',
            body:
                'PSBox uses its own Microsoft sign-in and streaming session. '
                'The existing PlayStation login flow and this app’s Xbox '
                'account state are not replaced or silently linked.',
          ),
          const SizedBox(height: 12),
          const Text(
            'PSBox is an unofficial third-party project. Its upstream source '
            'is GPL-3.0 licensed and is maintained separately.',
            style: TextStyle(color: Colors.white54, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: const Color(0xFF1D2B3A),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF70C7FF)),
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
                const SizedBox(height: 6),
                Text(
                  body,
                  style: const TextStyle(color: Colors.white70, height: 1.4),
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
