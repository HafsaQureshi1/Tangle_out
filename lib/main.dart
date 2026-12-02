import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'levels.dart';
import 'menu.dart';
import 'progress.dart';
import 'sound.dart';

/// Tests switch this off because they cannot download fonts.
bool kUseGoogleFonts = true;

/// Tests switch this off: a background isolate never finishes under fake time.
bool kGenerateInBackground = true;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  Sfx.instance.init();
  runApp(const TangleOutApp());
}

class TangleOutApp extends StatelessWidget {
  const TangleOutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tangle Out',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Palette.bgDeep,
      ),
      home: const SplashScreen(),
    );
  }
}

// ---------------------------------------------------------------------------
// Look & feel
// ---------------------------------------------------------------------------

class Palette {
  static const bgTop = Color(0xFF12383A);
  static const bgMid = Color(0xFF0A2124);
  static const bgDeep = Color(0xFF050E10);
  static const text = Color(0xFFF1FBF8);
  static const muted = Color(0xFF8FB3AE);
  static const glass = Color(0x12FFFFFF);
  static const glassBorder = Color(0x1EFFFFFF);
  static const peach = Color(0xFFFFC58A);
  static const coral = Color(0xFFFF7A85);
  static const ink = Color(0xFF2A1014);
  static const heart = Color(0xFFFF6B81);

  static const accent = LinearGradient(
    colors: [peach, coral],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Ribbon colours: soft, grown-up tones that still stand out on dark teal.
  static const ribbons = [
    Color(0xFFF2C98A), // champagne
    Color(0xFF8FD3AE), // sage
    Color(0xFFF29CA3), // dusty rose
    Color(0xFF8DB8F2), // steel blue
    Color(0xFFC3A6F2), // lavender
    Color(0xFFEDE6D6), // ivory
    Color(0xFFF5A97F), // apricot
    Color(0xFF7FD6D9), // mist
  ];
}

TextStyle font({
  double size = 14,
  FontWeight weight = FontWeight.w700,
  Color color = Palette.text,
  double? height,
  double? spacing,
  List<Shadow>? shadows,
}) {
  final base = TextStyle(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: spacing,
    shadows: shadows,
  );
  return kUseGoogleFonts ? GoogleFonts.nunito(textStyle: base) : base;
}

/// Deep teal gradient with a warm bloom and a cool one.
class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Palette.bgTop, Palette.bgMid, Palette.bgDeep],
          stops: [0, 0.5, 1],
        ),
      ),
      child: Stack(
        children: [
          const Positioned(
            top: -150,
            left: -100,
            child: _Bloom(color: Color(0x30FFC58A), size: 360),
          ),
          const Positioned(
            bottom: -170,
            right: -120,
            child: _Bloom(color: Color(0x2A3DDC97), size: 420),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _Bloom extends StatelessWidget {
  const _Bloom({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    );
  }
}

class Glass extends StatelessWidget {
  const Glass({super.key, required this.child, this.radius = 16, this.padding});
  final Widget child;
  final double radius;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Palette.glass,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Palette.glassBorder),
      ),
      child: child,
    );
  }
}

class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.big = false,
  });
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final bool big;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.95 : 1,
        duration: const Duration(milliseconds: 90),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: widget.big ? 46 : 22,
            vertical: widget.big ? 17 : 13,
          ),
          decoration: BoxDecoration(
            gradient: Palette.accent,
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(
                color: Palette.coral.withValues(alpha: 0.4),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(
                  widget.icon,
                  color: Palette.ink,
                  size: widget.big ? 26 : 20,
                ),
                const SizedBox(width: 8),
              ],
              Text(
                widget.label,
                style: font(
                  size: widget.big ? 22 : 16,
                  weight: FontWeight.w900,
                  color: Palette.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.badge,
  });
  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Palette.glass,
                  border: Border.all(color: Palette.glassBorder),
                ),
                child: Icon(
                  icon,
                  color: onTap == null
                      ? Palette.muted.withValues(alpha: 0.4)
                      : Palette.text,
                  size: 22,
                ),
              ),
              if (badge != null)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      gradient: Palette.accent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badge!,
                      style: font(
                        size: 11,
                        weight: FontWeight.w900,
                        color: Palette.ink,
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

class SoundButton extends StatelessWidget {
  const SoundButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: Sfx.instance.enabled,
      builder: (context, on, _) => GlassIconButton(
        icon: on ? Icons.volume_up_rounded : Icons.volume_off_rounded,
        tooltip: on ? 'Sound on' : 'Sound off',
        onTap: Sfx.instance.toggle,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ribbon drawing
// ---------------------------------------------------------------------------

/// Points of [pts] between fractional indices [from] and [to].
List<Offset> subPath(List<Offset> pts, double from, double to) {
  Offset at(double i) {
    final a = i.floor().clamp(0, pts.length - 1);
    final b = (a + 1).clamp(0, pts.length - 1);
    return Offset.lerp(pts[a], pts[b], i - a)!;
  }

  final out = <Offset>[at(from)];
  for (var i = from.floor() + 1; i < to; i++) {
    if (i > from) out.add(pts[i]);
  }
  out.add(at(to));
  return out;
}

/// Draws one ribbon: a slim line with a soft shadow and a neat arrowhead.
void paintRibbon(
  Canvas canvas,
  List<Offset> pts,
  Color color,
  double cell,
  Offset dir, {
  double opacity = 1,
  double headScale = 1,
  double highlight = 0,
  double thickness = 0.26,
}) {
  if (pts.length < 2) return;
  final w = cell * thickness;
  final path = Path()..moveTo(pts.first.dx, pts.first.dy);
  for (final p in pts.skip(1)) {
    path.lineTo(p.dx, p.dy);
  }
  Paint stroke(Color c, double width) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  if (highlight > 0) {
    canvas.drawPath(
      path,
      stroke(
        Colors.white.withValues(alpha: 0.4 * highlight * opacity),
        w + cell * 0.35,
      ),
    );
  }
  canvas.drawPath(
    path.shift(Offset(0, w * 0.5)),
    stroke(Colors.black.withValues(alpha: 0.4 * opacity), w),
  );
  canvas.drawPath(path, stroke(color.withValues(alpha: opacity), w));

  if (headScale <= 0) return;
  // Arrowhead, a little wider than the line.
  final tip = pts.last + dir * (cell * 0.34 * headScale);
  final back = pts.last - dir * (cell * 0.02);
  final side = Offset(-dir.dy, dir.dx) * (cell * 0.22 * headScale);
  final head = Path()
    ..moveTo(tip.dx, tip.dy)
    ..lineTo(back.dx + side.dx, back.dy + side.dy)
    ..lineTo(back.dx - side.dx, back.dy - side.dy)
    ..close();
  final fill = Paint()..color = color.withValues(alpha: opacity);
  final round = Paint()
    ..color = color.withValues(alpha: opacity)
    ..style = PaintingStyle.stroke
    ..strokeWidth = cell * 0.05
    ..strokeJoin = StrokeJoin.round;
  canvas.drawPath(
    head.shift(Offset(0, w * 0.22)),
    Paint()..color = Colors.black.withValues(alpha: 0.3 * opacity),
  );
  canvas.drawPath(head, fill);
  canvas.drawPath(head, round);
}

// ---------------------------------------------------------------------------
// Game
// ---------------------------------------------------------------------------

class _Anim {
  _Anim(this.index, this.exit, this.start, this.duration, this.travel);
  final int index;
  final bool exit;
  final double start; // seconds
  final double duration;
  final double travel; // cells
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.levelNumber});
  final int levelNumber;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  static const hintsPerLevel = 2;

  final Sfx _sfx = Sfx.instance;
  late final Ticker _ticker = createTicker(_onTick);
  double _now = 0;

  late Level _level;
  late int _levelNumber = widget.levelNumber;
  final Set<int> _removed = {};
  final Map<Cell, int> _owner = {};
  final List<_Anim> _anims = [];
  final Map<int, ({Offset pos, int t})> _downs = {};
  int _mistakes = 0;
  int _hints = hintsPerLevel;
  int? _hintIndex;
  double _hintAt = -10;
  double _shakeAt = -10;
  double _introAt = 0;
  bool _won = false;
  int _earned = 0;

  /// False while a level is being generated in the background.
  bool _ready = false;
  int _loadToken = 0;

  @override
  void initState() {
    super.initState();
    _load(_levelNumber);
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _view.dispose();
    super.dispose();
  }

  /// Builds level [n] off the UI thread (big levels take a moment), then shows it.
  Future<void> _load(int n) async {
    final token = ++_loadToken;
    setState(() {
      _levelNumber = n;
      _ready = false;
    });
    final level = kGenerateInBackground
        ? await compute(generateLevel, n)
        : generateLevel(n);
    final saved = await Progress.loadRun(n);
    if (!mounted || token != _loadToken) return;
    setState(() => _start(level, saved));
  }

  void _start(Level level, [SavedRun? saved]) {
    _level = level;
    _ready = true;
    _removed.clear();
    _anims.clear();
    _owner.clear();
    for (var i = 0; i < _level.ribbons.length; i++) {
      for (final c in _level.ribbons[i].cells) {
        _owner[c] = i;
      }
    }
    _mistakes = 0;
    _hints = hintsPerLevel;
    _hintIndex = null;
    _won = false;
    _introAt = _now;
    _fitPending = true;

    // Pick up where the player left off (app closed mid-level).
    if (saved != null) {
      for (final i in saved.cleared) {
        if (i < 0 || i >= _level.ribbons.length) continue;
        for (final c in _level.ribbons[i].cells) {
          if (_owner[c] == i) _owner.remove(c);
        }
        _removed.add(i);
      }
      _mistakes = saved.mistakes;
      _hints = saved.hints.clamp(0, hintsPerLevel);
    }
  }

  /// Saves the level in progress. Called after every move, so a killed app
  /// loses nothing.
  void _saveRun() {
    final cleared = {
      ..._removed,
      for (final a in _anims)
        if (a.exit) a.index,
    };
    Progress.saveRun(
      SavedRun(
        level: _levelNumber,
        mistakes: _mistakes,
        hints: _hints,
        cleared: cleared,
      ),
    );
  }

  double get _introLength => min(0.5 + _level.ribbons.length * 0.035, 1.5);

  bool _inside(Cell c) =>
      c.x >= 0 && c.y >= 0 && c.x < _level.size && c.y < _level.size;

  /// Free cells in front of ribbon [i]'s head, and whether the path reaches the edge.
  (int, bool) _scan(int i) {
    final r = _level.ribbons[i];
    var c = (x: r.head.x + r.dir.x, y: r.head.y + r.dir.y);
    var free = 0;
    while (_inside(c)) {
      if (_owner.containsKey(c)) return (free, false);
      free++;
      c = (x: c.x + r.dir.x, y: c.y + r.dir.y);
    }
    return (free, true);
  }

  void _onTick(Duration elapsed) {
    _now = elapsed.inMicroseconds / 1e6;
    final done = _anims.where((a) => _now >= a.start + a.duration).toList();
    for (final a in done) {
      _anims.remove(a);
      if (a.exit) _removed.add(a.index);
    }
    if (done.isNotEmpty) {
      if (!_won && _removed.length == _level.ribbons.length) _win();
    }
    // Only rebuild while something on the board is moving: a big board is a
    // lot of drawing, and an idle frame doesn't need any.
    final moving =
        done.isNotEmpty ||
        _anims.isNotEmpty ||
        _hintIndex != null ||
        _now - _introAt < _introLengthSafe + 0.1 ||
        _now - _shakeAt < 0.4;
    if (mounted && moving) setState(() {});
  }

  double get _introLengthSafe => _ready ? _introLength : 0;

  void _tap(Offset local, double cell) {
    if (_won) return;
    // Ribbons are thin, so a tap that lands just beside one still counts:
    // take the ribbon cell nearest the finger, within about one cell.
    final fx = local.dx / cell, fy = local.dy / cell;
    int? i;
    var best = 0.95 * 0.95;
    for (var y = fy.floor() - 1; y <= fy.floor() + 1; y++) {
      for (var x = fx.floor() - 1; x <= fx.floor() + 1; x++) {
        final owner = _owner[(x: x, y: y)];
        if (owner == null || _anims.any((a) => a.index == owner)) continue;
        final dx = x + 0.5 - fx, dy = y + 0.5 - fy;
        final d = dx * dx + dy * dy;
        if (d < best) {
          best = d;
          i = owner;
        }
      }
    }
    if (i == null) return;

    final (free, clear) = _scan(i);
    final r = _level.ribbons[i];
    if (clear) {
      // Leave the board: head runs to the edge and the tail follows it out.
      for (final cell in r.cells) {
        _owner.remove(cell);
      }
      if (_hintIndex == i) _hintIndex = null;
      final travel = (free + r.cells.length + 1).toDouble();
      _anims.add(_Anim(i, true, _now, 0.08 + travel / 370, travel)); // quick, but a touch slower than before
      _sfx.play('slide', volume: 0.8);
      _sfx.haptic(HapticKind.light);
    } else {
      final travel = free + 0.3;
      _anims.add(_Anim(i, false, _now, 0.26 + free * 0.05, travel));
      _mistakes++;
      _shakeAt = _now + (0.13 + free * 0.025);
      Future.delayed(Duration(milliseconds: (130 + free * 25)), () {
        _sfx.play('bump');
        _sfx.haptic(HapticKind.medium);
      });
    }
    _saveRun();
  }

  void _useHint() {
    if (_hints == 0 || _won) return;
    for (var i = 0; i < _level.ribbons.length; i++) {
      if (_removed.contains(i) || _anims.any((a) => a.index == i)) continue;
      if (_scan(i).$2) {
        setState(() {
          _hints--;
          _hintIndex = i;
          _hintAt = _now;
        });
        _saveRun();
        _sfx.play('hint');
        return;
      }
    }
  }

  void _restart() {
    _sfx.play('tap', volume: 0.7);
    // Same level again: reuse it instead of generating it a second time.
    Progress.clearRun();
    setState(() => _start(_level));
  }

  void _win() {
    _won = true;
    // Stars: perfect run = 3, a few bumps = 2, anything more = 1.
    _earned = _mistakes == 0 ? 3 : (_mistakes <= 3 ? 2 : 1);
    Progress.complete(_levelNumber, _earned);
    Progress.clearRun();
    _sfx.play('win');
    _sfx.haptic(HapticKind.heavy);
    for (var s = 0; s < _earned; s++) {
      Future.delayed(
        Duration(milliseconds: 650 + s * 220),
        () => _sfx.play('star', volume: 0.8),
      );
    }
  }

  void _next() {
    _sfx.play('tap', volume: 0.7);
    _load(min(_levelNumber + 1, kLevelCount));
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return _loadingScreen();
    final shake = _now - _shakeAt;
    final shakeX = shake >= 0 && shake < 0.35
        ? sin(shake * 70) * 7 * (1 - shake / 0.35)
        : 0.0;

    return Scaffold(
      body: Backdrop(
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: Column(
                          children: [
                            _topBar(),
                            const SizedBox(height: 12),
                            _statusRow(),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // The board floats free: pinch to zoom, drag to look around.
                  Expanded(
                    child: Transform.translate(
                      offset: Offset(shakeX, 0),
                      child: _board(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14, top: 4),
                    child: _bottomBar(),
                  ),
                ],
              ),
              if (_won && _anims.isEmpty) _resultOverlay(win: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _loadingScreen() {
    return Scaffold(
      body: Backdrop(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 44,
                height: 44,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Palette.peach,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Level $_levelNumber',
                style: font(size: 26, weight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              Text(
                'Tangling the ribbons…',
                style: font(
                  size: 15,
                  weight: FontWeight.w600,
                  color: Palette.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Zoom & pan ----------

  /// Opening view: zoomed in so ribbons are easy to tap. On these big boards
  /// that means the picture runs off the screen and the player pans around.
  void _openingView() {
    if (_viewport.isEmpty) return;
    final px = _level.size * kCell;
    final fitScale = min(_viewport.width / px, _viewport.height / px) * 0.94;
    const onScreenCell = 18.0; // pixels per cell on screen
    final s = max(fitScale, onScreenCell / kCell);
    final focus = _busiestSpot(
      _viewport.width / (kCell * s),
      _viewport.height / (kCell * s),
    );
    // Centre the view on [focus] (in board pixels).
    _setView(
      s,
      _viewport.width / 2 - focus.dx * s,
      _viewport.height / 2 - focus.dy * s,
    );
  }

  /// The centre (board pixels) of the screen-sized window that holds the most
  /// of the picture, so a ring or moon doesn't open on its empty middle.
  Offset _busiestSpot(double winW, double winH) {
    final n = _level.size;
    final w = min(winW.floor(), n), h = min(winH.floor(), n);
    // Summed-area table of picture cells.
    final sum = List.generate(n + 1, (_) => List.filled(n + 1, 0));
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        sum[y + 1][x + 1] =
            (_level.mask[y * n + x] ? 1 : 0) +
            sum[y][x + 1] +
            sum[y + 1][x] -
            sum[y][x];
      }
    }
    var best = double.negativeInfinity;
    var spot = Offset(n * kCell / 2, n * kCell / 2);
    for (var y0 = 0; y0 + h <= n; y0++) {
      for (var x0 = 0; x0 + w <= n; x0++) {
        final count =
            sum[y0 + h][x0 + w] -
            sum[y0][x0 + w] -
            sum[y0 + h][x0] +
            sum[y0][x0];
        final cx = x0 + w / 2, cy = y0 + h / 2;
        // Ties go to the window nearest the middle of the board.
        final score = count - (pow(cx - n / 2, 2) + pow(cy - n / 2, 2)) * 1e-4;
        if (score > best) {
          best = score;
          spot = Offset(cx * kCell, cy * kCell);
        }
      }
    }
    return spot;
  }

  static const double kCell = 30; // board pixels per cell at 100% zoom
  final TransformationController _view = TransformationController();
  Size _viewport = Size.zero;
  bool _fitPending = true;

  void _setView(double scale, double dx, double dy) {
    _view.value = Matrix4(
      scale,
      0,
      0,
      0,
      0,
      scale,
      0,
      0,
      0,
      0,
      1,
      0,
      dx,
      dy,
      0,
      1,
    );
  }

  /// Shows the whole picture, centred.
  void _fit() {
    if (_viewport.isEmpty) return;
    final px = _level.size * kCell;
    final s = min(_viewport.width / px, _viewport.height / px) * 0.94;
    _setView(
      s,
      (_viewport.width - px * s) / 2,
      (_viewport.height - px * s) / 2,
    );
  }

  /// Zooms by [factor] around the middle of the screen.
  void _zoom(double factor) {
    final m = _view.value;
    final s = m.getMaxScaleOnAxis();
    final t = m.getTranslation();
    final ns = (s * factor).clamp(0.2, 4.0);
    final k = ns / s;
    final cx = _viewport.width / 2, cy = _viewport.height / 2;
    _setView(ns, cx + k * (t.x - cx), cy + k * (t.y - cy));
    _sfx.play('tap', volume: 0.4);
  }

  Widget _topBar() {
    return Row(
      children: [
        GlassIconButton(
          icon: Icons.arrow_back_rounded,
          tooltip: 'Back',
          onTap: () => Navigator.of(context).maybePop(),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                'TANGLE OUT',
                style: font(size: 11, color: Palette.muted, spacing: 3),
              ),
              Text(
                'Level $_levelNumber',
                style: font(size: 24, weight: FontWeight.w900),
              ),
            ],
          ),
        ),
        const SoundButton(),
      ],
    );
  }

  Widget _statusRow() {
    final left = _level.ribbons.length - _removed.length;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // No hearts: you can bump as often as you like, it only costs stars.
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Glass(
              radius: 22,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.close_rounded,
                    color: _mistakes == 0 ? Palette.muted : Palette.heart,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  TweenAnimationBuilder<double>(
                    key: ValueKey(_mistakes),
                    tween: Tween(begin: 1.35, end: 1),
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutBack,
                    builder: (context, s, child) =>
                        Transform.scale(scale: s, child: child),
                    child: Text(
                      _mistakes == 1 ? '1 mistake' : '$_mistakes mistakes',
                      style: font(size: 15, weight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Glass(
              radius: 22,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.gesture_rounded,
                    color: Palette.peach,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$left left',
                    style: font(size: 15, weight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _bottomBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GlassIconButton(
          icon: Icons.refresh_rounded,
          tooltip: 'Restart level',
          onTap: _restart,
        ),
        const SizedBox(width: 14),
        Glass(
          radius: 30,
          padding: const EdgeInsets.all(3),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Zoom out',
                onPressed: () => _zoom(1 / 1.35),
                icon: const Icon(Icons.remove_rounded, color: Palette.text),
              ),
              IconButton(
                tooltip: 'Show whole board',
                onPressed: () {
                  _sfx.play('tap', volume: 0.4);
                  _fit();
                },
                icon: const Icon(
                  Icons.fit_screen_rounded,
                  color: Palette.peach,
                ),
              ),
              IconButton(
                tooltip: 'Zoom in',
                onPressed: () => _zoom(1.35),
                icon: const Icon(Icons.add_rounded, color: Palette.text),
              ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        GlassIconButton(
          icon: Icons.lightbulb_rounded,
          tooltip: 'Hint',
          badge: '$_hints',
          onTap: _hints > 0 && !_won ? _useHint : null,
        ),
      ],
    );
  }

  Widget _board() {
    final px = _level.size * kCell;
    return LayoutBuilder(
      builder: (context, box) {
        final vp = Size(box.maxWidth, box.maxHeight);
        if (vp != _viewport || _fitPending) {
          _viewport = vp;
          _fitPending = false;
          WidgetsBinding.instance.addPostFrameCallback((_) => _openingView());
        }
        return InteractiveViewer(
          transformationController: _view,
          constrained: false,
          boundaryMargin: EdgeInsets.all(px),
          minScale: 0.2,
          maxScale: 4,
          child: Listener(
  behavior: HitTestBehavior.opaque,
  onPointerDown: (e) => _downs[e.pointer] =
      (pos: e.localPosition, t: DateTime.now().millisecondsSinceEpoch),
  onPointerMove: (e) {
    final d = _downs[e.pointer];
    if (d != null && (e.localPosition - d.pos).distance > 18) {
      _downs.remove(e.pointer);
    }
  },
  onPointerCancel: (e) => _downs.remove(e.pointer),
  onPointerUp: (e) {
    final d = _downs.remove(e.pointer);
    if (d == null) return;
    final ms = DateTime.now().millisecondsSinceEpoch - d.t;
    if (ms < 350) _tap(e.localPosition, kCell);
  },
  child: RepaintBoundary(
              child: CustomPaint(
                size: Size(px, px),
                painter: _BoardPainter(
                  level: _level,
                  cell: kCell,
                  removed: _removed,
                  anims: _anims,
                  now: _now,
                  introT: ((_now - _introAt) / _introLength).clamp(0.0, 1.0),
                  hintIndex: _hintIndex,
                  hintPulse: _hintIndex == null
                      ? 0
                      : (0.5 + 0.5 * sin((_now - _hintAt) * 6)),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _resultOverlay({required bool win}) {
    return Positioned.fill(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        builder: (context, v, child) => BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10 * v, sigmaY: 10 * v),
          child: Container(
            color: Palette.bgDeep.withValues(alpha: 0.55 * v),
            child: Opacity(
              opacity: v,
              child: Transform.scale(scale: 0.92 + 0.08 * v, child: child),
            ),
          ),
        ),
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(28),
            padding: const EdgeInsets.fromLTRB(28, 30, 28, 26),
            constraints: const BoxConstraints(maxWidth: 360),
            decoration: BoxDecoration(
              color: Palette.bgMid,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Palette.glassBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 50,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (win)
                  _stars()
                else
                  const Icon(
                    Icons.heart_broken_rounded,
                    color: Palette.heart,
                    size: 54,
                  ),
                const SizedBox(height: 16),
                Text(
                  win ? 'Untangled!' : 'Out of hearts',
                  style: font(size: 32, weight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text(
                  win
                      ? 'Level $_levelNumber complete'
                      : 'Look for a ribbon with a clear path.',
                  textAlign: TextAlign.center,
                  style: font(
                    size: 16,
                    weight: FontWeight.w600,
                    color: Palette.muted,
                  ),
                ),
                const SizedBox(height: 26),
                if (win && _levelNumber < kLevelCount)
                  PrimaryButton(
                    label: 'Next level',
                    icon: Icons.arrow_forward_rounded,
                    onTap: _next,
                  )
                else
                  PrimaryButton(
                    label: win ? 'Play again' : 'Try again',
                    icon: Icons.refresh_rounded,
                    onTap: _restart,
                  ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(
                    'All levels',
                    style: font(size: 15, color: Palette.muted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stars() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var s = 0; s < 3; s++)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 650 + s * 220),
            builder: (context, v, _) {
              final local = ((v * (650 + s * 220) - (400 + s * 220)) / 250)
                  .clamp(0.0, 1.0);
              final on = s < _earned;
              return Padding(
                padding: EdgeInsets.only(
                  left: 4,
                  right: 4,
                  bottom: s == 1 ? 14 : 0,
                ),
                child: Transform.scale(
                  scale: on ? Curves.easeOutBack.transform(local) : 1,
                  child: Icon(
                    Icons.star_rounded,
                    size: s == 1 ? 64 : 50,
                    color: on
                        ? Palette.peach
                        : Palette.muted.withValues(alpha: 0.25),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _BoardPainter extends CustomPainter {
  _BoardPainter({
    required this.level,
    required this.cell,
    required this.removed,
    required this.anims,
    required this.now,
    required this.introT,
    required this.hintIndex,
    required this.hintPulse,
  });

  final Level level;
  final double cell;
  final Set<int> removed;
  final List<_Anim> anims;
  final double now;
  final double introT;
  final int? hintIndex;
  final double hintPulse;

  Offset _center(Cell c) => Offset((c.x + 0.5) * cell, (c.y + 0.5) * cell);

  @override
  void paint(Canvas canvas, Size size) {
    // Faint dots trace the level's picture.
    final dot = Paint()..color = Colors.white.withValues(alpha: 0.08);
    for (var y = 0; y < level.size; y++) {
      for (var x = 0; x < level.size; x++) {
        if (level.mask[y * level.size + x]) {
          canvas.drawCircle(_center((x: x, y: y)), cell * 0.05, dot);
        }
      }
    }

    final n = level.ribbons.length;
    for (var i = 0; i < n; i++) {
      if (removed.contains(i)) continue;
      final r = level.ribbons[i];
      final color = Palette.ribbons[r.color % Palette.ribbons.length];
      final dir = Offset(r.dir.x.toDouble(), r.dir.y.toDouble());
      final len = r.cells.length;

      // Path continued straight past the head so the ribbon can slide out.
      final pts = [
        for (final c in r.cells) _center(c),
        for (var k = 1; k <= level.size + len + 2; k++)
          _center((x: r.head.x + r.dir.x * k, y: r.head.y + r.dir.y * k)),
      ];

      // Intro: ribbons draw themselves in, one after another.
      final appear = ((introT * (n * 0.35 + 1) - i * 0.35)).clamp(0.0, 1.0);
      if (appear <= 0) continue;

      _Anim? anim;
      for (final a in anims) {
        if (a.index == i) anim = a;
      }
      var offset = 0.0;
      var opacity = 1.0;
      if (anim != null) {
        final t = ((now - anim.start) / anim.duration).clamp(0.0, 1.0);
        // A leaving ribbon fades as it flies off past the picture.
if (anim.exit && t > 0.8) opacity = 1 - (t - 0.8) / 0.2;
        offset = anim.exit
            ? anim.travel * t
            : anim.travel *
                  (t < 0.5
                      ? Curves.easeOut.transform(t * 2)
                      : 1 - Curves.easeIn.transform((t - 0.5) * 2));
      }

      final grow = Curves.easeOutCubic.transform(appear);
      final from = offset;
      final to = offset + (len - 1) * grow;
      if (to - from < 0.01) continue;
      final seg = subPath(pts, from, to);
      paintRibbon(
        canvas,
        seg,
        anim != null && !anim.exit
            ? Color.lerp(color, Colors.white, 0.25)!
            : color,
        cell,
        dir,
        opacity: opacity,
        headScale: grow,
        highlight: i == hintIndex ? hintPulse : 0,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BoardPainter old) => true;
}
