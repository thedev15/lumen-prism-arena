# LUMEN — Prism Arena

A brilliant-white Flutter arcade game, **built end-to-end by [Scada](https://scadacode.cv)** — an AI agent harness by Precious Akinloye ([@thedev15](https://github.com/thedev15)) — then QA'd as a paying user and fixed through follow-up prompts. Scada wrote the game, the screens, the local Dart backend, the tests, and later built and signed the Android APK itself.

## Download (Android)

Grab **`lumen-prism-arena.apk`** from the [v1.0.0 release](https://github.com/thedev15/lumen-prism-arena/releases/tag/v1.0.0), tap it on your phone, allow "install unknown apps" when Android asks, then Install → Open. It shows up as **LUMEN**. Android 7.0+.

- Version 1.0.0 (code 1), ~48 MB, signature verified
- SHA-256: `03824c241a2e42aa96b86c6be128aa00cee792bca1db0189f5f18665600aa76d`

## How to play

You are a glowing orb in a stark white arena. **Press and drag** anywhere to steer. Sweep up faceted prisms to build your combo multiplier, dodge the shards closing in, protect your hearts, and beat the clock. Clear the target to earn up to three stars per level, spend the light you collect in the shop, and climb the leaderboard.

## Features

- **8 hand-tuned levels** — target prisms rise from 8 to 26, the clock from 45 s to 75 s, shards from 2 to 9, and every level drifts a little faster than the last.
- **Drag-to-move orb gameplay** — collect prisms, dodge shards, survive the timer.
- **Combo, health, timer and stars** — chain prism pickups for a multiplier, protect your health, beat the clock and earn up to three stars per level.
- **Shop** — unlock orb skins and upgrades (magnet radius, bonus health, bonus seconds) with the light you collect.
- **Achievements** — milestone goals tracked as you play.
- **Leaderboard** — local high scores, optionally synced to the bundled Dart backend.
- **Daily reward** — a claimable daily drop on the home screen.
- **Settings and profile** — player name, sound and music toggles, haptics, and progress reset.
- **Game feel** — animations, particle bursts, motion trails, screen shake and haptic feedback.

## Controls

- **Touch / mouse:** press and drag anywhere on the arena to steer the orb toward your finger or pointer.
- **Menus:** tap or click buttons to move between Home, Levels, Shop, Achievements, Leaderboard and Settings.
- **Pause:** use the on-screen pause control during a level.

## Architecture


lumen_game/
├── lib/
│   ├── main.dart                     # App entry point
│   ├── app/
│   │   └── lumen_app.dart            # MaterialApp, theme, routing
│   ├── data/
│   │   ├── backend_client.dart       # Leaderboard / profile API client
│   │   ├── http_transport_io.dart    # Native HTTP transport
│   │   ├── http_transport_web.dart   # Web HTTP transport
│   │   └── http_transport_stub.dart  # Fallback transport
│   ├── game/
│   │   ├── game_engine.dart          # Core loop, physics, collisions, scoring
│   │   ├── arena_painter.dart        # CustomPainter for arena, orb, prisms, shards
│   │   └── levels.dart               # Level, shop and achievement tables
│   ├── models/
│   │   └── models.dart               # Game state, shop, achievement, score models
│   ├── screens/
│   │   ├── home_screen.dart          # Landing hub + daily reward
│   │   ├── levels_screen.dart        # Level select with stars
│   │   ├── game_screen.dart          # Live gameplay + HUD
│   │   ├── shop_screen.dart          # Skins and upgrades
│   │   ├── achievements_screen.dart  # Achievement list
│   │   ├── leaderboard_screen.dart   # Local / remote high scores
│   │   └── settings_screen.dart      # Profile, toggles, reset
│   ├── state/
│   │   └── game_store.dart           # Persistent progress, light, settings
│   ├── theme/
│   │   └── lumen_theme.dart          # Brilliant-white visual theme
│   └── widgets/
│       └── common.dart               # Shared buttons, cards, panels
├── backend/
│   ├── server.dart                   # Optional local Dart HTTP server (port 8787)
│   ├── data.json                     # Local persistence for the server
│   └── README.md                     # Backend endpoints and notes
├── test/
│   ├── game_engine_test.dart         # Engine / scoring tests
│   ├── store_test.dart               # Persistence tests
│   └── widget_test.dart              # Widget smoke tests
├── web/                              # Web host page, manifest, preview assets
├── android/                          # Android runner project
└── pubspec.yaml                      # Dependencies and assets


## Run the app

Fetch dependencies, then launch on your target of choice:

bash
flutter pub get

# Web (Chrome)
flutter run -d chrome

# Android (emulator or USB device)
flutter run -d android


For a production web build:

bash
flutter build web --release


The output lands in `build/web/`.

## Optional backend

The game runs fully standalone. To add persistence for profile, results, leaderboard, shop and daily rewards, start the bundled server in a second terminal:

bash
dart backend/server.dart


It listens on **`http://localhost:8787`** (pass a port argument to change it) and saves state to `backend/data.json`. See `backend/README.md` for the endpoint list.

## Verify

bash
flutter analyze
flutter test
flutter build web --release


## Honest limits

- **The backend is local-only.** `backend/server.dart` is a small development server for your machine or LAN. There is no hosted, authenticated or production-hardened leaderboard; scores are not tamper-proof and there is no account system.
- **Sound and music toggles are settings only for now.** They persist your preference, but the project currently ships **no audio assets**, so no sound or music plays yet.
- **Offline fallback.** If the backend is not running or a request fails, the app falls back to its built-in offline mode without blocking play. Web builds also work as a static site with no server at all.
- **Haptics are platform-dependent.** They fire where the device or browser supports them and are skipped where it does not.
- **One save slot per device/browser.** Progress lives in local storage; clearing site data or app data resets it.
