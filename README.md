# Website

https://fsvieira.github.io/consistency/
	
# Consistency

Consistency puzzle game is a version of the well-known logic puzzle called zebra, often called Einstein's Riddle or Einstein's Puzzle because it is said to have been invented by Albert Einstein as a boy. It is also known as Sherlock puzzle because is a deduction puzzle game worth of the best detective.

In pen and paper version normally you have clues like: 
1. There are five houses.
2. The Englishman lives in the red house.
3. The Spaniard owns the dog.
4. Coffee is drunk in the green house
...

The Consistency puzzle game is similar but with graphical clues, where a grid is alredy set with 
all possible items (persons, fruit, ...) per cell.

The goal of the puzzle game is to logically deduct all items positions in the provided grid, only one solution
is possible and each puzzle has a different set of clues that makes it unique.

There is many grids sizes (4x4, 4x5, ... 6x6) and difficulty level increases with grid size. 

Have fun!

------------------------------------
Features:
- A mix of challenge and fun puzzles, ranging from easy to difficult,
- More than 1000 free puzzles,
- Several grid sizes: 4x4, 4x5, 5x4, 5x5, 5x6, 6x5, 6x6,
- Organize clues with two clue lists,
- Filter clues by item,
- Visualize your thinking with the simulation mode,
- Remove/add items from grid cells,
- Restart puzzle,
- Bad choice alert, with disable option,
- All puzzle progress is automatically saved.

# Play
 * Android: https://play.google.com/store/apps/details?id=com.fsvieira.consistency
 * Desktop: https://fsvieira.itch.io/consistency

# Contribute
There is number of ways to make a contribution to this project, you can contribute with code, testing, distribution and 
any other way you see fit. 
	
Rigth now I really would like to add more themes/images sets to the game, and so I am seeking for people artistic inclined 
to add more images sets to the game, they don't need to be perfect but they must have a consistency look and feel.

# Build instructions (Flutter migration)

The app was migrated from the Ionic/AngularJS `www-dev/` codebase to Flutter.

## Requirements

- Flutter SDK (stable) — https://docs.flutter.dev/get-install
- Dart 3.x (bundled with Flutter)

## Run / build

```bash
# Get dependencies
flutter pub get

# Analyze code
flutter analyze

# Run tests
flutter test

# Web (primary non-mobile target, compiles and runs)
flutter build web

# Android debug APK
flutter build apk --debug

# Android release bundle (Play Store)
flutter build appbundle --release

# Desktop Linux
flutter build linux
```

## Notes

- Puzzle data lives in `assets/puzzles/pack_0.json` … `pack_6.json`, converted
  from the encrypted `www-dev/res/packs/pack_N.json` (sjcl, password
  `^NUz8v_yK^^KME=`) into plain-text JSON.
- Sounds in `assets/res/sounds/`, music in `assets/res/music/`.
- Progress and settings are stored locally with `shared_preferences` (no SQLite).
- Linux desktop build requires the system package `libgstreamer1.0-dev` for the
  `audioplayers` plugin; install it if building on Linux.
- Windows desktop build requires a Windows machine (or cross-compilation with
  limitations).

	
