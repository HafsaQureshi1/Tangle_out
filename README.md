# Tangle Out

A very hard arrow puzzle, built with Flutter.
Hundreds of long ribbons are knotted into a picture. Each one ends in an arrow.
Tap a ribbon and it slides out the way its arrow points, but only if nothing is in its way.
Find the right order and untangle the whole picture.

<p align="center">
  <img src="screenshots/level_1.png" width="260" alt="Level 1 as it opens, zoomed in">
  <img src="screenshots/level_1_full.png" width="260" alt="Level 1 zoomed out: a star made of 195 ribbons">
  <img src="screenshots/level_60_full.png" width="260" alt="Level 60 zoomed out: a ring made of over 500 ribbons">
</p>

## Features

- **Hard from the first level**: level 1 already has about 195 ribbons, and the last levels have more than 500, each around 10 cells long.
- **60 levels, each a picture**: star, moon, heart, tree, arrow, square, diamond, house, hexagon, circle, plus and ring, repeating at larger sizes.
- **Always solvable**: every level is built together with a solution, so there is always a way out. A test checks all 60.
- **Bigger than the screen**: boards run from about 50 to over 120 cells across. Pinch to zoom, drag to look around, or use the minus, fit and plus buttons.
- **No lives to lose**: bump into another ribbon as often as you like. Mistakes only cost stars.
- **Stars and hints**: no mistakes earns 3 stars, up to 3 mistakes earns 2, more earns 1. Each level has 2 hints that highlight a ribbon that can leave.
- **Continue where you left off**: the level and every ribbon already removed are saved after each tap.
- **Smooth on big boards**: levels are generated in the background, and the board only redraws while something moves.
- **Sound and haptics**: a whoosh when a ribbon leaves, a thud when it bumps, chimes for stars, plus phone vibration, with an on/off switch.
- **Premium look**: deep teal background, bold ribbons in soft colours (easy to tap, even zoomed out), ribbons that draw themselves in at the start of a level, and an animated splash screen.

## How to play

1. Tap a ribbon. It slides out in the direction of its arrow.
2. If another ribbon is in the way, it bumps back and counts as a mistake.
3. Clear every ribbon to finish the level and unlock the next one.
4. Work from the outside in: the ribbons on the edge usually have to go first.

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.38 or newer.

```bash
flutter pub get
flutter run
```

## Build an Android APK

```bash
flutter build apk --release
```

The file is written to `build/app/outputs/flutter-apk/app-release.apk`.
It is signed with Flutter's default debug key, which is fine for installing on your own phone.
Publishing to the Play Store needs your own release key.

## How the levels are made

`lib/levels.dart` builds every level from its number, so the same level always looks the same.

1. The level's picture is laid on a grid, and the board is sized so every picture has a similar number of cells.
2. The picture is packed with long, winding random paths.
3. The level is then solved in advance: any path whose end has a clear line to the edge is removed, and that end becomes its arrow. When nothing can leave, a long path is cut where one of the new ends has a clear exit.
4. The ribbon removed at each step is the one whose exit crosses the most ribbons already removed, so the outer ribbons block the inner ones and the order really matters.

The order found in step 3 is a guaranteed solution.

## Project layout

| Path | What it holds |
|---|---|
| `lib/main.dart` | App setup, theme, ribbon drawing, and the game screen (taps, animations, zoom, saving) |
| `lib/levels.dart` | Picture shapes and the level generator |
| `lib/menu.dart` | Splash screen, menu, level map, and how-to-play sheet |
| `lib/progress.dart` | Unlocked levels, stars, and the saved level in progress |
| `lib/sound.dart` | Sound effects and haptics |
| `assets/sounds/` | Sound effects (WAV) |
| `assets/icon/` | App icon source images |
| `screenshots/` | Images used in this README |
| `test/` | Tests, including a check that all 60 levels can be solved |

## Built with

- Flutter and Dart
- [`shared_preferences`](https://pub.dev/packages/shared_preferences) for progress and the saved level
- [`audioplayers`](https://pub.dev/packages/audioplayers) for sound
- [`google_fonts`](https://pub.dev/packages/google_fonts) (Nunito)
- [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons) and [`flutter_native_splash`](https://pub.dev/packages/flutter_native_splash)

The sound effects and app icon were made for this game.

## Tests

```bash
flutter test
```

To print the size, ribbon count and difficulty of sample levels:

```bash
flutter test test/level_stats_test.dart
```
