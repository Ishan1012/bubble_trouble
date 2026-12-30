# Bubble Trouble

A cross-platform **Bubble Trouble** arcade game built from scratch in **Flutter** without an external game engine, featuring parabolic bouncing ball physics, expanding harpoon-string missiles, multi-tier ball splitting, progressive levels, and dual keyboard + touch controls.

## 📦 Technologies

- `Flutter` (SDK `^3.14.4`)
- `Dart`
- `material_ui` (`^1.1.0`)
- `cupertino_icons` (`^1.0.8`)
- `flutter_lints` (`^6.0.0`)
- `flutter_test`

## 🎯 Features

Here's what you can do with Bubble Trouble:

- **Dual Keyboard & Touch Controls** - Move left/right and fire harpoon missiles using desktop keyboard arrows + Spacebar (`KeyboardListener`) or on-screen touch buttons (`MyButton`).
- **Harpoon-String Missile with Mid-Shot Lock** - Fire expanding vertical missiles anchored to their launch position (`midShot` lock) so player movement mid-flight never drags the active shot.
- **Parabolic Ball Physics & Multi-Tier Splitting** - Bounce balls with parabolic gravity and wall reflection (`[-1.0, 1.0]`), splitting `large` balls into two `medium` balls and `medium` balls into two `small` balls on hit.
- **Levels, Scoring & Lives HUD** - Track your `Level`, `Score`, and `Lives` (3 lives per run) with automatic level progression and a Game Over **Play Again** reset dialog.

## 👨‍🎓 The Process

I wanted to build a classic 2D arcade game in pure Flutter without pulling in a heavy third-party game engine, relying instead on Flutter's own `Stack`, `Alignment(x, y)` normalized coordinates, and `Timer.periodic` state loops.

The main technical challenge was keeping physics, collision detection, and input responsive across both desktop web viewports and mobile screens. Using `LayoutBuilder` to measure the `flex: 3` arena height dynamically and converting pixel heights into `[-1.0, 1.0]` coordinates via `heightToPosition` made collision checks and parabolic bounces scale cleanly across screen sizes.

## 🏗️ How I Built It

I structured the project in `app/` across four incremental phases:

### Phase 1: Project Scaffold & Responsive Layout
Separated entry-point bootstrapping (`main.dart` -> `app.dart` -> `HomePage`) and built the `3:1` `Column` split (`flex: 3` game arena, `flex: 1` control bar) with parameterized `MyButton` widgets.

### Phase 2: Player Movement & Harpoon Missile
Added `MyPlayer` with `[-1.0, 1.0]` clamping, `KeyboardListener` + `FocusNode` bindings for desktop arrows/Spacebar, and `MyMissile` driven by `Timer.periodic` with a `midShot` launch lock.

### Phase 3: Parabolic Ball Physics & Game Over
Added `MyBall`, horizontal wall reflection (`Direction.left` / `Direction.right`), parabolic vertical bounce (`-5 * time^2 + velocity * time`), `heightToPosition` missile-to-ball collision, and `playerDies()` Game Over handling with a **Play Again** reset flow.

### Phase 4: Multi-Ball Splitting, Levels & HUD
Introduced `BallState` and `BallSize` (`large`, `medium`, `small`) for multi-tier splitting, replaced single-ball state with `List<BallState>`, added a top-of-arena `Level`/`Score`/`Lives` HUD, and polished `MyMissile` with a harpoon head tip.

### Phase 5: Testing & Verification
Added unit and widget tests in `app/test/widget_test.dart` covering `BallState.split()`, layout proportions, input clamping, `midShot` lock, collision splitting, level advancement, and 3-lives Game Over reset.

## 🏫 What I Learned Along the Way

This project taught me many important lessons:

- **Normalized Coordinate Systems**: Mapping arena positions to `[-1.0, 1.0]` with `Alignment(x, y)` and `heightToPosition` keeps game logic independent of screen resolution.
- **Timer Lifecycle Discipline**: Cancelling both `_gameTimer` and `_missileTimer` in `dispose()` and guarding callbacks with `mounted` prevents subtle state leaks and test failures.
- **Incremental Phased Architecture**: Separating rendering widgets (`MyPlayer`, `MyMissile`, `MyBall`, `MyButton`) and state models (`BallState`) from `HomePage` made each phase easy to test and extend.

### Overall Growth:

Building Bubble Trouble from scratch deepened my understanding of custom game loops in Flutter, responsive widget composition, and writing deterministic widget tests for timer-driven UI state.

## 🔧 How It Could Be Improved

Bubble Trouble is evolving, and there's always room for growth:

- **Key-Repeat / Continuous Movement**: Support `KeyRepeatEvent` or hold-to-move gestures so holding Left/Right moves the player smoothly without repeated taps.
- **Custom Sprites & Sound Effects**: Replace geometric shapes with custom pixel/vector sprites and add pop/shoot audio feedback.
- **Ticker-Driven Frame Loop**: Migrate from `Timer.periodic` to a `Ticker` / `SingleTickerProviderStateMixin` for delta-time-normalized 60+ FPS animations.

## 🪧 Running the Project

To run the project in your local environment, follow these steps:

1. Clone the repository to your local machine.
2. Navigate to the Flutter app directory and install dependencies:
   ```bash
   cd app
   flutter pub get
   ```
3. Run the app on Chrome, desktop, or a connected mobile device:
   ```bash
   flutter run
   ```
4. For Flutter Web (`flutter run -d chrome`), open the local `http://localhost:<port>` URL printed in your console.

## 🎥 Video

