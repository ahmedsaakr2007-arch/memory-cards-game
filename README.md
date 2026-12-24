# لعبة الذاكرة — Memory Cards Game

Interactive memory cards game built with Flutter and Dart. Arabic first, right to left, works on web and Android.

## Features

- Home screen with deck choice (Animals / Fruits) and three difficulty levels (Easy 6 pairs, Medium 8 pairs, Hard 12 pairs).
- Card matching with a 3D flip animation, matched pairs stay open with a check badge.
- Timer, move counter and score with a speed bonus per match and a small penalty for a wrong pair.
- Sound effects for flip, match, wrong pair and win, with a sound on/off switch that applies everywhere.
- Best score per deck and difficulty saved on the device (shared_preferences).
- Result screen with star rating, score, time, moves, new-best badge, replay and back to home.
- Responsive board: the grid is measured from the screen, so it fills a phone in portrait and scales up on tablets and desktop.

## Run

```bash
flutter pub get
flutter run -d chrome
```

## Web build

```bash
flutter build web --release
```

Output goes to `build/web`. Serve that folder from any static host.

## Android APK

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`.

A release build needs a signing config. The repo ships `android/key.properties.example`; copy it to `android/key.properties` and point it at a keystore:

```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Without a keystore the build falls back to debug signing, which installs on any phone but should not be used for a store release.

The CI workflow `.github/workflows/android.yml` builds the APK and attaches it to a GitHub release, so no Android SDK is needed locally.

## Structure

```
lib/
  main.dart              app shell, sound state, best scores bootstrap
  game/game_core.dart    models, deck and level config, game controller, scoring, best scores, sound service
  ui/theme.dart          palette and theme
  ui/home_screen.dart    home screen
  ui/game_screen.dart    board, stats, progress, result overlay
  ui/widgets.dart        card tile, stat chip, result sheet
test/game_core_test.dart unit tests for deck building, matching, scoring and best scores
```

## Assets and licences

- Card art: Microsoft Fluent Emoji 3D, MIT licence (`assets/cards/LICENSE.txt`).
- Font: Tajawal, SIL Open Font License.
- Sound effects: generated for this project.
