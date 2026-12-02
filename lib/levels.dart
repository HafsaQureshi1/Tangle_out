import 'dart:math';

/// A grid cell (column x, row y).
typedef Cell = ({int x, int y});

/// One ribbon on the board. [cells] run from tail to head; the ribbon leaves the
/// board by sliding its head in [dir].
class Ribbon {
  Ribbon(this.cells, this.dir, this.color);

  final List<Cell> cells;
  final Cell dir;
  final int color;

  Cell get head => cells.last;
}

class Level {
  Level(this.number, this.size, this.ribbons, this.mask, this.shapeName);

  final int number;
  final int size;
  final List<Ribbon> ribbons;

  /// Cells that belong to the level's picture (row-major, size*size).
  final List<bool> mask;
  final String shapeName;

  bool inShape(Cell c) => mask[c.y * size + c.x];
}

const int kLevelCount = 60;

/// Board side length for a level: 57x57 at level 1, growing to 100x100.
/// Far bigger than a phone screen on purpose: the player pans and zooms.
/// The board can be zoomed and panned, so it may be bigger than the screen.
int boardSizeFor(int n) => min(57 + (n - 1), 100);

// ---------------------------------------------------------------------------
// Picture shapes. Each takes u, v in 0..1 (v grows downwards).
// ---------------------------------------------------------------------------

typedef Shape = bool Function(double u, double v);

bool _inPolygon(double x, double y, List<List<double>> pts) {
  var inside = false;
  for (var i = 0, j = pts.length - 1; i < pts.length; j = i++) {
    final xi = pts[i][0], yi = pts[i][1], xj = pts[j][0], yj = pts[j][1];
    if ((yi > y) != (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) {
      inside = !inside;
    }
  }
  return inside;
}

final List<List<double>> _starPts = [
  for (var i = 0; i < 10; i++)
    [
      0.5 + (i.isEven ? 0.49 : 0.21) * cos(-pi / 2 + i * pi / 5),
      0.53 + (i.isEven ? 0.49 : 0.21) * sin(-pi / 2 + i * pi / 5),
    ],
];

final Map<String, Shape> kShapes = {
  'Square': (u, v) => (u - 0.5).abs() < 0.47 && (v - 0.5).abs() < 0.47,
  'Heart': (u, v) {
    final x = (u - 0.5) * 2.5, y = (0.42 - v) * 2.5;
    final a = x * x + y * y - 1;
    return a * a * a - x * x * y * y * y <= 0;
  },
  'House': (u, v) {
    if (v < 0.46) return (u - 0.5).abs() <= (v - 0.02) * 1.08;
    final door = (u - 0.5).abs() < 0.1 && v > 0.72;
    return (u - 0.5).abs() <= 0.4 && v < 0.98 && !door;
  },
  'Diamond': (u, v) => (u - 0.5).abs() + (v - 0.5).abs() <= 0.5,
  'Star': (u, v) => _inPolygon(u, v, _starPts),
  'Ring': (u, v) {
    final r = sqrt(pow(u - 0.5, 2) + pow(v - 0.5, 2));
    return r <= 0.49 && r >= 0.2;
  },
  'Tree': (u, v) {
    if (v > 0.8) return (u - 0.5).abs() < 0.09;
    final tier = v < 0.32
        ? (v - 0.02) * 1.2
        : (v < 0.58 ? (v - 0.22) * 1.2 : (v - 0.44) * 1.3);
    return (u - 0.5).abs() <= tier;
  },
  'Moon': (u, v) {
    final a = sqrt(pow(u - 0.5, 2) + pow(v - 0.5, 2)) <= 0.48;
    final b = sqrt(pow(u - 0.72, 2) + pow(v - 0.38, 2)) <= 0.38;
    return a && !b;
  },
  'Hexagon': (u, v) {
    final x = (u - 0.5).abs(), y = (v - 0.5).abs();
    return y <= 0.43 && x <= 0.49 - y * 0.577;
  },
  'Plus': (u, v) =>
      ((u - 0.5).abs() < 0.18 && (v - 0.5).abs() < 0.49) ||
      ((v - 0.5).abs() < 0.18 && (u - 0.5).abs() < 0.49),
  'Circle': (u, v) => sqrt(pow(u - 0.5, 2) + pow(v - 0.5, 2)) <= 0.49,
  'Arrow': (u, v) {
    if (v < 0.5) return (u - 0.5).abs() <= v * 0.98;
    return (u - 0.5).abs() < 0.2 && v < 0.99;
  },
};

/// Lighter pictures first, the densest ones last in each cycle of twelve.
/// The square sits mid-cycle because it is kept small (see generateLevel).
const _shapeOrder = [
  'Star', 'Moon', 'Heart', 'Tree', 'Arrow', 'Square', //
  'Diamond', 'House', 'Hexagon', 'Circle', 'Plus', 'Ring',
];

String shapeFor(int n) => _shapeOrder[(n - 1) % _shapeOrder.length];

/// Builds level [n]. The same number always gives the same level.
///
/// 1. The picture is packed with long, winding random paths.
/// 2. The level is then "played" in advance: any path with an end whose
///    straight line to the board edge is clear can leave, so it is removed and
///    that end becomes its arrowhead. This repeats until the board is empty.
///    (If nothing can leave, the smallest remaining path is dropped.)
///
/// Every level therefore has at least one solution: the order found in step 2.
/// Outer ribbons get removed first in that order, so they sit across the exit
/// lines of the inner ones and the player has to untangle from the outside in.
Level generateLevel(int n) {
  final rng = Random(n * 7919 + 13);
  final shapeName = shapeFor(n);
  final shape = kShapes[shapeName]!;
  // Pictures cover different amounts of their board (a star much less than a
  // square). Scale the board so every picture has about the same number of
  // cells as 60% of a boardSizeFor(n) square: difficulty then rises steadily.
  var covered = 0;
  for (var y = 0; y < 64; y++) {
    for (var x = 0; x < 64; x++) {
      if (shape((x + 0.5) / 64, (y + 0.5) / 64)) covered++;
    }
  }
  final fraction = covered / (64 * 64);
  final size = (boardSizeFor(n) * sqrt(0.6 / fraction)).round().clamp(40, 130);
  final mask = [
    for (var y = 0; y < size; y++)
      for (var x = 0; x < size; x++) shape((x + 0.5) / size, (y + 0.5) / size),
  ];

  // Long, winding ribbons that weave between each other.
  final minLen = 14;
  final maxLen = (40 + n).clamp(40, 90);
  const dirs = <Cell>[(x: 1, y: 0), (x: -1, y: 0), (x: 0, y: 1), (x: 0, y: -1)];

  bool inside(Cell c) => c.x >= 0 && c.y >= 0 && c.x < size && c.y < size;
  bool usable(Cell c) => inside(c) && mask[c.y * size + c.x];
  Cell add(Cell a, Cell b) => (x: a.x + b.x, y: a.y + b.y);

  // ---- 1. Pack the picture with paths ----
  final owner = <Cell, int>{};
  final paths = <List<Cell>>[];
  final cells = [
    for (var y = 0; y < size; y++)
      for (var x = 0; x < size; x++)
        if (mask[y * size + x]) (x: x, y: y),
  ]..shuffle(rng);

  for (final start in cells) {
    if (owner.containsKey(start)) continue;
    final len = minLen + rng.nextInt(maxLen - minLen + 1);
    final path = <Cell>[start];
    owner[start] = paths.length;
    // Grow from the front; if it gets boxed in, keep growing from the back.
    // Growing both ways gives much longer ribbons in a packed picture.
    for (final atEnd in [true, false]) {
      Cell? last;
      while (path.length < len) {
        final cur = atEnd ? path.last : path.first;
        final options = [
          for (final d in dirs)
            if (usable(add(cur, d)) && !owner.containsKey(add(cur, d))) d,
        ];
        if (options.isEmpty) break;
        // Mostly straight with turns: gives long corridors and spirals.
        final straight =
            last != null && options.contains(last) && rng.nextDouble() < 0.7;
        final d = straight ? last : options[rng.nextInt(options.length)];
        final next = add(cur, d);
        if (atEnd) {
          path.add(next);
        } else {
          path.insert(0, next);
        }
        owner[next] = paths.length;
        last = d;
      }
    }

    if (path.length == 1) {
      // A lone cell: tack it onto a neighbouring path's end if possible.
      var merged = false;
      for (final d in dirs) {
        final o = owner[add(start, d)];
        if (o == null || o == paths.length) continue;
        final p = paths[o];
        if (p.last == add(start, d)) {
          p.add(start);
        } else if (p.first == add(start, d)) {
          p.insert(0, start);
        } else {
          continue;
        }
        owner[start] = o;
        merged = true;
        break;
      }
      if (!merged) owner.remove(start);
      continue;
    }
    paths.add(path);
  }

  // ---- 2. Solve it in advance to pick each ribbon's arrowhead ----
  final alive = {for (var i = 0; i < paths.length; i++) i};
  final cellOwner = {
    for (var i = 0; i < paths.length; i++)
      for (final c in paths[i]) c: i,
  };

  bool clear(Cell head, Cell d) {
    var c = add(head, d);
    while (inside(c)) {
      if (cellOwner.containsKey(c)) return false;
      c = add(c, d);
    }
    return true;
  }

  final ribbons = <Ribbon>[];
  final removedOwner = <Cell, int>{};
  // How often the dry run picks the most-blocked ribbon instead of any ribbon.
  final hardness = (0.92 + n * 0.001).clamp(0.92, 0.99);
  while (alive.isNotEmpty) {
    final ready = <(int, List<Cell>, Cell)>[];
    for (final i in alive) {
      final p = paths[i];
      final endA = p.last,
          dirA = (
            x: p.last.x - p[p.length - 2].x,
            y: p.last.y - p[p.length - 2].y,
          );
      final endB = p.first,
          dirB = (x: p.first.x - p[1].x, y: p.first.y - p[1].y);
      if (clear(endA, dirA)) ready.add((i, p, dirA));
      if (clear(endB, dirB)) ready.add((i, p.reversed.toList(), dirB));
    }
    if (ready.isEmpty) {
      // Stuck. Look for a cut that opens a new end with a clear exit while
      // leaving both halves as long as possible, so ribbons stay long.
      (int, int)? bestCut;
      var bestScore = 0;
      final longFirst = alive.toList()
        ..sort((a, b) => paths[b].length - paths[a].length);
      // Big boards have many long paths: search enough of them for a clean cut.
      for (final i in longFirst.take(200)) {
        final p = paths[i];
        if (p.length < 6) break;
        for (var k = 3; k <= p.length - 3; k++) {
          final score = min(k, p.length - k);
          if (score <= bestScore) continue;
          final aEnd = p[k - 1],
              aDir = (x: p[k - 1].x - p[k - 2].x, y: p[k - 1].y - p[k - 2].y);
          final bEnd = p[k],
              bDir = (x: p[k].x - p[k + 1].x, y: p[k].y - p[k + 1].y);
          if (clear(aEnd, aDir) || clear(bEnd, bDir)) {
            bestScore = score;
            bestCut = (i, k);
          }
        }
      }
      if (bestCut != null) {
        final (i, k) = bestCut;
        final p = paths[i];
        paths[i] = p.sublist(0, k);
        paths.add(p.sublist(k));
        alive.add(paths.length - 1);
        for (final c in paths.last) {
          cellOwner[c] = paths.length - 1;
        }
        continue;
      }
      // No clean cut: snip two cells off the longest path...
      final longest = alive.reduce(
        (a, b) => paths[a].length >= paths[b].length ? a : b,
      );
      final p = paths[longest];
      if (p.length >= 4) {
        // Snip just two cells off one end, so the long ribbon stays long.
        final k = rng.nextBool() ? 2 : p.length - 2;
        paths[longest] = p.sublist(0, k);
        paths.add(p.sublist(k));
        alive.add(paths.length - 1);
        for (final c in paths.last) {
          cellOwner[c] = paths.length - 1;
        }
        continue;
      }
      // ...and only if every path is tiny, drop the smallest one.
      final drop = alive.reduce(
        (a, b) => paths[a].length <= paths[b].length ? a : b,
      );
      alive.remove(drop);
      for (final c in paths[drop]) {
        cellOwner.remove(c);
      }
      continue;
    }
    // Pick the ready ribbon whose exit line crosses the most ribbons already
    // taken off in this dry run. Those ribbons are still on the real board, so
    // they all stand in its way: more of them means a longer chain to untangle.
    int blockers((int, List<Cell>, Cell) r) {
      final (_, cs, d) = r;
      final seen = <int>{};
      var c = add(cs.last, d);
      while (inside(c)) {
        final o = removedOwner[c];
        if (o != null) seen.add(o);
        c = add(c, d);
      }
      return seen.length;
    }

    var pickIndex = rng.nextInt(ready.length);
    if (rng.nextDouble() < hardness) {
      var best = -1;
      for (var k = 0; k < ready.length; k++) {
        final s = blockers(ready[k]) * 4 + rng.nextInt(3);
        if (s > best) {
          best = s;
          pickIndex = k;
        }
      }
    }
    final (i, cellsInOrder, d) = ready[pickIndex];
    ribbons.add(Ribbon(cellsInOrder, d, rng.nextInt(1 << 20)));
    alive.remove(i);
    for (final c in paths[i]) {
      cellOwner.remove(c);
      removedOwner[c] = ribbons.length - 1;
    }
  }

  // ---- 3. Colour ribbons so touching neighbours rarely match ----
  const colors = 8;
  final placed = <Cell, int>{};
  for (var i = 0; i < ribbons.length; i++) {
    for (final c in ribbons[i].cells) {
      placed[c] = i;
    }
  }
  final chosen = <int, int>{};
  final colored = <Ribbon>[];
  for (var i = 0; i < ribbons.length; i++) {
    final taken = <int>{};
    for (final c in ribbons[i].cells) {
      for (final d in dirs) {
        final o = placed[add(c, d)];
        if (o != null && o != i && chosen[o] != null) taken.add(chosen[o]!);
      }
    }
    final free = [
      for (var k = 0; k < colors; k++)
        if (!taken.contains(k)) k,
    ];
    final pick = free.isEmpty
        ? ribbons[i].color % colors
        : free[ribbons[i].color % free.length];
    chosen[i] = pick;
    colored.add(Ribbon(ribbons[i].cells, ribbons[i].dir, pick));
  }

  return Level(n, size, colored, mask, shapeName);
}
