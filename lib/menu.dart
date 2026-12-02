import 'package:flutter/material.dart';

import 'levels.dart';
import 'main.dart';
import 'progress.dart';
import 'sound.dart';

Route<T> fadeRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 450),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, anim, _, child) {
      final a = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: a,
        child: ScaleTransition(
          scale: Tween(begin: 0.96, end: 1.0).animate(a),
          child: child,
        ),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// Logo: three ribbons knotted in a rounded tile
// ---------------------------------------------------------------------------

class Logo extends StatelessWidget {
  const Logo({super.key, this.size = 132, this.progress = 1});
  final double size;

  /// 0..1: how much of each ribbon is drawn (used for the splash animation).
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1D5554), Color(0xFF0B2427)],
        ),
        border: Border.all(color: Palette.glassBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: CustomPaint(painter: _LogoPainter(progress)),
    );
  }
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.progress);
  final double progress;

  static const _ribbons = [
    // (cells tail->head on a 4x4 grid, direction, colour)
    ([(0, 3), (0, 2), (0, 1), (1, 1), (2, 1)], (1, 0), 0),
    ([(3, 3), (2, 3), (1, 3), (1, 2), (2, 2)], (1, 0), 2),
    ([(1, 0), (2, 0), (3, 0), (3, 1), (3, 2)], (0, 1), 3),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final pad = size.width * 0.14;
    final cell = (size.width - pad * 2) / 4;
    Offset at((int, int) c) =>
        Offset(pad + (c.$1 + 0.5) * cell, pad + (c.$2 + 0.5) * cell);
    for (var i = 0; i < _ribbons.length; i++) {
      final (cells, dir, color) = _ribbons[i];
      final local = ((progress * 1.6) - i * 0.3).clamp(0.0, 1.0);
      if (local <= 0) continue;
      final pts = [for (final c in cells) at(c)];
      final grow = Curves.easeOutCubic.transform(local);
      paintRibbon(
        canvas,
        subPath(pts, 0, (pts.length - 1) * grow),
        Palette.ribbons[color],
        cell,
        Offset(dir.$1.toDouble(), dir.$2.toDouble()),
        headScale: grow,
        thickness: 0.3,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LogoPainter old) => old.progress != progress;
}

class BrandTitle extends StatelessWidget {
  const BrandTitle({super.key, this.size = 40});
  final double size;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (r) => Palette.accent.createShader(r),
      child: Text(
        'Tangle Out',
        style: font(
          size: size,
          weight: FontWeight.w900,
          color: Colors.white,
          spacing: -0.5,
        ),
      ),
    );
  }
}

const kTagline = 'Tap a ribbon. Set it free.';

// ---------------------------------------------------------------------------
// Splash
// ---------------------------------------------------------------------------

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void initState() {
    super.initState();
    _c.forward().then((_) {
      if (mounted) {
        Navigator.of(context).pushReplacement(fadeRoute(const MenuScreen()));
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Backdrop(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            final logoIn = Curves.easeOutBack.transform(
              (t / 0.25).clamp(0.0, 1.0),
            );
            final title = Curves.easeOut.transform(
              ((t - 0.35) / 0.2).clamp(0.0, 1.0),
            );
            final line = Curves.easeOut.transform(
              ((t - 0.5) / 0.2).clamp(0.0, 1.0),
            );
            final bar = ((t - 0.3) / 0.65).clamp(0.0, 1.0);
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.scale(
                    scale: 0.6 + 0.4 * logoIn,
                    child: Logo(progress: ((t - 0.1) / 0.45).clamp(0.0, 1.0)),
                  ),
                  const SizedBox(height: 28),
                  Opacity(
                    opacity: title,
                    child: Transform.translate(
                      offset: Offset(0, 14 * (1 - title)),
                      child: const BrandTitle(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Opacity(
                    opacity: line,
                    child: Text(
                      kTagline,
                      style: font(
                        size: 16,
                        weight: FontWeight.w600,
                        color: Palette.muted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                  Opacity(
                    opacity: line,
                    child: Container(
                      width: 170,
                      height: 5,
                      alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(
                        color: Palette.glass,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: FractionallySizedBox(
                        widthFactor: bar,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: Palette.accent,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Opacity(
                    opacity: line * 0.8,
                    child: Text(
                      'Loading ${(bar * 100).round()}%',
                      style: font(
                        size: 12,
                        weight: FontWeight.w600,
                        color: Palette.muted,
                        spacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Menu
// ---------------------------------------------------------------------------

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  int _unlocked = 1;
  int _stars = 0;

  /// Level left unfinished last time, if any: Play continues it.
  int? _resume;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final u = await Progress.unlocked();
    final s = await Progress.stars();
    final run = await Progress.savedRun();
    if (mounted) {
      setState(() {
        _unlocked = u;
        _resume = run?.level;
        _stars = s.values.fold(0, (a, b) => a + b);
      });
    }
  }

  Future<void> _open(Widget page) async {
    Sfx.instance.play('tap', volume: 0.7);
    await Navigator.of(context).push(fadeRoute(page));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Backdrop(
        child: SafeArea(
          child: Stack(
            children: [
              const Positioned(top: 12, right: 16, child: SoundButton()),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Logo(size: 120),
                      const SizedBox(height: 22),
                      const BrandTitle(),
                      const SizedBox(height: 6),
                      Text(
                        kTagline,
                        style: font(
                          size: 15,
                          weight: FontWeight.w600,
                          color: Palette.muted,
                        ),
                      ),
                      const SizedBox(height: 26),
                      Glass(
                        radius: 22,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'LEVEL',
                              style: font(
                                size: 12,
                                color: Palette.muted,
                                spacing: 2,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$_unlocked',
                              style: font(size: 22, weight: FontWeight.w900),
                            ),
                            Container(
                              width: 1,
                              height: 22,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              color: Palette.glassBorder,
                            ),
                            const Icon(
                              Icons.star_rounded,
                              color: Palette.peach,
                              size: 22,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '$_stars',
                              style: font(size: 22, weight: FontWeight.w900),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 34),
                      PrimaryButton(
                        label: _resume != null ? 'Continue' : 'Play',
                        icon: Icons.play_arrow_rounded,
                        big: true,
                        onTap: () => _open(
                          GameScreen(levelNumber: _resume ?? _unlocked),
                        ),
                      ),
                      const SizedBox(height: 18),
                      MenuButton(
                        icon: Icons.grid_view_rounded,
                        label: 'Levels',
                        onTap: () => _open(const LevelsScreen()),
                      ),
                      const SizedBox(height: 12),
                      MenuButton(
                        icon: Icons.help_outline_rounded,
                        label: 'How to Play',
                        onTap: () => showHowToPlay(context),
                      ),
                    ],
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

class MenuButton extends StatelessWidget {
  const MenuButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Glass(
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Row(
              children: [
                Icon(icon, color: Palette.peach, size: 22),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: font(size: 16, weight: FontWeight.w800),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Palette.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void showHowToPlay(BuildContext context) {
  Sfx.instance.play('tap', volume: 0.7);
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
      decoration: BoxDecoration(
        color: Palette.bgMid,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Palette.glassBorder),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('How to Play', style: font(size: 24, weight: FontWeight.w900)),
            const SizedBox(height: 18),
            _step(
              Icons.touch_app_rounded,
              'Tap a ribbon. It slides out the way its arrow points.',
            ),
            _step(
              Icons.block_rounded,
              'If another ribbon is in the way, it bumps back. That counts as a mistake.',
            ),
            _step(
              Icons.all_inclusive_rounded,
              'No lives to lose: keep trying until the board is clear.',
            ),
            _step(
              Icons.star_rounded,
              'No mistakes = 3 stars, up to 3 = 2 stars. Stuck? Use a hint.',
            ),
            const SizedBox(height: 10),
            Center(
              child: PrimaryButton(
                label: 'Got it',
                onTap: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _step(IconData icon, String text) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            gradient: Palette.accent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: Palette.ink, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Text(
              text,
              style: font(size: 15, weight: FontWeight.w600, height: 1.4),
            ),
          ),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Level map
// ---------------------------------------------------------------------------

class LevelsScreen extends StatefulWidget {
  const LevelsScreen({super.key});

  @override
  State<LevelsScreen> createState() => _LevelsScreenState();
}

class _LevelsScreenState extends State<LevelsScreen> {
  int _unlocked = 1;
  Map<int, int> _stars = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final u = await Progress.unlocked();
    final s = await Progress.stars();
    if (mounted) {
      setState(() {
        _unlocked = u;
        _stars = s;
      });
    }
  }

  Future<void> _play(int n) async {
    Sfx.instance.play('tap', volume: 0.7);
    await Navigator.of(context).push(fadeRoute(GameScreen(levelNumber: n)));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Backdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        GlassIconButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: 'Back',
                          onTap: () => Navigator.of(context).maybePop(),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              'Levels',
                              style: font(size: 26, weight: FontWeight.w900),
                            ),
                          ),
                        ),
                        const SizedBox(width: 46),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.only(bottom: 24),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 0.82,
                            ),
                        itemCount: kLevelCount,
                        itemBuilder: (context, i) => _tile(i + 1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tile(int n) {
    final locked = n > _unlocked;
    final current = n == _unlocked;
    final stars = _stars[n] ?? 0;
    return GestureDetector(
      onTap: locked ? null : () => _play(n),
      child: Column(
        children: [
          Expanded(
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: current ? Palette.accent : null,
                  color: current
                      ? null
                      : (locked ? const Color(0x08FFFFFF) : Palette.glass),
                  border: Border.all(
                    color: current ? Colors.transparent : Palette.glassBorder,
                  ),
                  boxShadow: current
                      ? [
                          BoxShadow(
                            color: Palette.coral.withValues(alpha: 0.4),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: locked
                    ? Icon(
                        Icons.lock_rounded,
                        color: Palette.muted.withValues(alpha: 0.5),
                        size: 22,
                      )
                    : Text(
                        '$n',
                        style: font(
                          size: 24,
                          weight: FontWeight.w900,
                          color: current ? Palette.ink : Palette.text,
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var s = 0; s < 3; s++)
                Icon(
                  Icons.star_rounded,
                  size: 14,
                  color: s < stars
                      ? Palette.peach
                      : Palette.muted.withValues(alpha: locked ? 0.12 : 0.3),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
