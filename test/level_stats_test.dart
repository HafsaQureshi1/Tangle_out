import 'package:flutter_test/flutter_test.dart';
import 'package:tangle_out/levels.dart';

/// Prints ribbon counts per level so difficulty can be checked at a glance.
void main() {
  test('level stats', () {
    final rows = <String>[];
    for (final n in [1, 2, 3, 6, 10, 20, 30, 44, 50, 59, 60]) {
      final sw = Stopwatch()..start();
      final l = generateLevel(n);
      final ms = sw.elapsedMilliseconds;
      final occ = {for (final r in l.ribbons) ...r.cells};
      var free = 0;
      for (final r in l.ribbons) {
        var c = (x: r.head.x + r.dir.x, y: r.head.y + r.dir.y);
        var ok = true;
        while (c.x >= 0 && c.y >= 0 && c.x < l.size && c.y < l.size) {
          if (occ.contains(c)) ok = false;
          c = (x: c.x + r.dir.x, y: c.y + r.dir.y);
        }
        if (ok) free++;
      }
      // Rounds needed if every free ribbon is removed at once each round:
      // a measure of how deep the chain of blockers goes.
      var rounds = 0;
      final left = {for (var i = 0; i < l.ribbons.length; i++) i};
      while (left.isNotEmpty) {
        final occNow = {for (final i in left) ...l.ribbons[i].cells};
        final freeNow = [
          for (final i in left)
            if (() {
              final r = l.ribbons[i];
              var c = (x: r.head.x + r.dir.x, y: r.head.y + r.dir.y);
              while (c.x >= 0 && c.y >= 0 && c.x < l.size && c.y < l.size) {
                if (occNow.contains(c)) return false;
                c = (x: c.x + r.dir.x, y: c.y + r.dir.y);
              }
              return true;
            }())
              i,
        ];
        if (freeNow.isEmpty) break;
        left.removeAll(freeNow);
        rounds++;
      }
      final shapeCells = l.mask.where((m) => m).length;
      final fill = (occ.length * 100 / shapeCells).round();
      final avg = (occ.length / l.ribbons.length).toStringAsFixed(1);
      rows.add(
        'L$n ${l.shapeName} ${l.size}x${l.size} ribbons=${l.ribbons.length} '
        'avgLen=$avg freeAtStart=$free rounds=$rounds fill=$fill% ${ms}ms',
      );
    }
    // ignore: avoid_print
    print(rows.join('\n'));
  });
}
