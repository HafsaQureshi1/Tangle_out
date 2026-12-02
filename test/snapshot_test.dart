import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tangle_out/main.dart';
import 'package:tangle_out/sound.dart';

/// Renders a few levels to PNG files so the board can be looked at without a
/// browser. Set SNAPSHOT_DIR to choose where they go. Text shows as boxes in
/// tests (no real fonts), but the ribbons are drawn exactly as in the app.
/// Optional FONT_DIR: Flutter's material_fonts folder, so text and icons render
/// for real instead of as boxes.
Future<void> _loadFonts(String fontDir) async {
  Future<ByteData> read(String name) async =>
      ByteData.sublistView(File('$fontDir/$name').readAsBytesSync());
  final roboto = FontLoader('Roboto');
  for (final f in [
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
    'roboto-black.ttf',
  ]) {
    roboto.addFont(read(f));
  }
  await roboto.load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(read('materialicons-regular.otf'))).load();
}

void main() {
  final dir = Platform.environment['SNAPSHOT_DIR'];
  final fontDir = Platform.environment['FONT_DIR'];
  final levels = (Platform.environment['SNAPSHOT_LEVELS'] ?? '1,12,48')
      .split(',')
      .map(int.parse);

  for (final level in levels) {
    testWidgets('snapshot level $level', (tester) async {
      if (dir == null) return;
      if (fontDir != null) await tester.runAsync(() => _loadFonts(fontDir));
      kUseGoogleFonts = false;
      kGenerateInBackground = false;
      Sfx.disabled = true;
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          home: RepaintBoundary(
            key: key,
            child: GameScreen(levelNumber: level),
          ),
        ),
      );
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      // SNAPSHOT_FIT=1: press "Show whole board" first, to see the full picture.
      final fit = Platform.environment['SNAPSHOT_FIT'] == '1';
      if (fit) {
        await tester.tap(find.byTooltip('Show whole board'));
        await tester.pump(const Duration(milliseconds: 200));
      }

      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File(
          '$dir/level_$level${fit ? '_full' : ''}.png',
        ).writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    });
  }
}
