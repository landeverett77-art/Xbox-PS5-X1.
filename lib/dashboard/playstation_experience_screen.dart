import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Login-only PlayStation account entry point.
/// Sony credentials are entered only on Sony's official website.
class PlayStationExperienceScreen extends StatefulWidget {
  const PlayStationExperienceScreen({super.key});

  @override
  State<PlayStationExperienceScreen> createState() =>
      _PlayStationExperienceScreenState();
}

class _PlayStationExperienceScreenState
    extends State<PlayStationExperienceScreen> {
  static const _platform = MethodChannel('com.example.app/engine_platform');
  static const _names = ['PlayStation 5', 'PlayStation 4', 'PlayStation 3'];
  static const _accents = [
    Color(0xFF55B9FF),
    Color(0xFF2589E8),
    Color(0xFF8A9DBD),
  ];

  int _generation = 0;
  bool _openingSignIn = false;

  Future<void> _openSignIn() async {
    if (_openingSignIn) return;
    setState(() => _openingSignIn = true);
    try {
      await _platform.invokeMethod<void>('openPlayStationSignIn');
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? 'Could not open PlayStation sign-in.')),
      );
    } on MissingPluginException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Official PlayStation sign-in handoff is available on Android.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _openingSignIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accents[_generation];
    return Scaffold(
      backgroundColor: const Color(0xFF070D19),
      body: SafeArea(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(const Color(0xFF101B31), accent, .2)!,
                const Color(0xFF070D19),
              ],
            ),
          ),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PLAYSTATION',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                                letterSpacing: 3,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Account sign-in',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 29,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CircleAvatar(
                        backgroundColor: accent.withValues(alpha: .18),
                        child: Icon(Icons.lock_outline, color: accent),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'Choose your console generation',
                    style: TextStyle(color: Colors.white.withValues(alpha: .72)),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      for (var i = 0; i < _names.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _generation = i),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: _generation == i
                                    ? _accents[i].withValues(alpha: .2)
                                    : Colors.white.withValues(alpha: .05),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _generation == i
                                      ? _accents[i]
                                      : Colors.white12,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  'PS${5 - i}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                sliver: SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: accent.withValues(alpha: .45)),
                      gradient: LinearGradient(
                        colors: [
                          accent.withValues(alpha: .24),
                          const Color(0xFF15233A),
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.account_circle_outlined, color: accent, size: 42),
                        const SizedBox(height: 18),
                        Text(
                          _names[_generation],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Use your existing PlayStation account. Sign-in opens on Sony’s official website.',
                          style: TextStyle(color: Colors.white70, height: 1.5),
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _openingSignIn ? null : _openSignIn,
                            icon: _openingSignIn
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.open_in_browser),
                            label: Text(
                              _openingSignIn
                                  ? 'Opening PlayStation…'
                                  : 'Continue to PlayStation sign-in',
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: accent,
                              foregroundColor: const Color(0xFF07101E),
                              padding: const EdgeInsets.symmetric(vertical: 15),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 30),
                sliver: SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .045),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.verified_user_outlined,
                            color: Color(0xFF83C7FF), size: 20),
                        SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            'Your password, passkey and verification codes stay with Sony. This dashboard does not collect credentials or read your PSN profile, games, trophies, friends or activity. Browser sign-in does not mean the account is linked to this app.',
                            style: TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
