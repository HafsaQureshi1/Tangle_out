import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tangle_out/levels.dart';
import 'package:tangle_out/main.dart';
import 'package:tangle_out/sound.dart';

void main() {
  setUp(() {
    kUseGoogleFonts = false;
    kGenerateInBackground = false;
    Sfx.disabled = true;
    SharedPreferences.setMockInitialValues({});
  });

  test('every level can be cleared by removing ribbons in some order', () {
    for (var n = 1; n <= kLevelCount; n++) {
      final level = generateLevel(n);
      expect(
        level.ribbons.length,
        greaterThanOrEqualTo(18),
        reason: 'level $n has too few ribbons',
      );
      // Not every ribbon may be free at the start: the order has to matter.
      final startFree = [
        for (final r in level.ribbons)
          if (() {
            final occ = {for (final o in level.ribbons) ...o.cells};
            var c = (x: r.head.x + r.dir.x, y: r.head.y + r.dir.y);
            while (c.x >= 0 &&
                c.y >= 0 &&
                c.x < level.size &&
                c.y < level.size) {
              if (occ.contains(c)) return false;
              c = (x: c.x + r.dir.x, y: c.y + r.dir.y);
            }
            return true;
          }())
            r,
      ];
      expect(
        startFree.length,
        lessThan(level.ribbons.length * 0.6),
        reason: 'level $n is too open',
      );
      final left = {for (var i = 0; i < level.ribbons.length; i++) i};
      while (left.isNotEmpty) {
        final occupied = {for (final i in left) ...level.ribbons[i].cells};
        int? free;
        for (final i in left) {
          final r = level.ribbons[i];
          var c = (x: r.head.x + r.dir.x, y: r.head.y + r.dir.y);
          var clear = true;
          while (c.x >= 0 && c.y >= 0 && c.x < level.size && c.y < level.size) {
            if (occupied.contains(c)) clear = false;
            c = (x: c.x + r.dir.x, y: c.y + r.dir.y);
          }
          if (clear) {
            free = i;
            break;
          }
        }
        expect(free, isNotNull, reason: 'level $n got stuck');
        left.remove(free);
      }
    }
  });

  testWidgets('splash leads to the menu, Play opens level 1', (tester) async {
    await tester.pumpWidget(const TangleOutApp());
    await tester.pumpAndSettle();
    expect(find.text('Levels'), findsOneWidget);

    await tester.ensureVisible(find.text('Play'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play'));
    // The game board animates every frame, so pump a fixed time instead of settling.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Level 1'), findsOneWidget);
  });

  testWidgets('a level reopens where it was left', (tester) async {
    final total = generateLevel(1).ribbons.length;
    // Saved run: level 1, 2 mistakes, 1 hint left, ribbons 0, 1 and 2 already out.
    SharedPreferences.setMockInitialValues({'flutter.run': '1|2|1|0,1,2'});
    await tester.pumpWidget(const MaterialApp(home: GameScreen(levelNumber: 1)));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('${total - 3} left'), findsOneWidget);
    expect(find.text('2 mistakes'), findsOneWidget);
  });

  testWidgets('a saved run for another level is ignored', (tester) async {
    final total = generateLevel(2).ribbons.length;
    SharedPreferences.setMockInitialValues({'flutter.run': '1|2|1|0,1,2'});
    await tester.pumpWidget(const MaterialApp(home: GameScreen(levelNumber: 2)));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('$total left'), findsOneWidget);
    expect(find.text('0 mistakes'), findsOneWidget);
  });

  testWidgets('level screen fits a small phone', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(home: GameScreen(levelNumber: 50)),
    );
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });
}
