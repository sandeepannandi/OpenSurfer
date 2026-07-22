# OpenSurfer

A 3D endless runner game built with Flutter and the Flame engine.

## Gameplay

The player runs forward automatically on a procedurally generated road. Navigate three lanes to collect coins and avoid obstacles. Speed increases over time.

- Move between 3 lanes (left, center, right)
- Jump over obstacles
- Slide under barriers
- Collect rotating coins for points
- Score is based on distance + coins collected

## Controls

| Action   | Desktop          | Mobile          |
|----------|------------------|-----------------|
| Left     | Left Arrow / A   | Swipe Left      |
| Right    | Right Arrow / D  | Swipe Right     |
| Jump     | Up Arrow / W     | Swipe Up / Tap  |
| Slide    | Down Arrow / S   | Swipe Down      |

## Architecture

```
lib/
  main.dart                    -- App entry point
  game/
    endless_runner_game.dart   -- Game orchestrator
    components/
      player/                  -- Player state, physics, penguin rendering
      obstacles/               -- Obstacle types with object pooling
      coins/                   -- Coin patterns with object pooling
      world/                   -- Procedural road, environment, sky, mountains
      particles/               -- Dust, coin sparkle, jump, death effects
    systems/
      input_system.dart        -- Keyboard and swipe input handling
      scoring_system.dart      -- Distance, coins, high score tracking
      difficulty_system.dart   -- Progressive speed and gap scaling
      collision_system.dart    -- 3D AABB collision detection
    ui/
      hud_overlay.dart         -- Score and coin display
      menu_screen.dart         -- Home screen
      pause_menu.dart          -- Pause overlay
      game_over_screen.dart    -- Score summary and restart
      settings_screen.dart     -- Music and sound toggles
    audio/
      audio_manager.dart       -- BGM and SFX management
    utils/
      constants.dart           -- Game constants
      math_utils.dart          -- Vec3 math
      game_camera.dart         -- 3D perspective camera projection
```

## Packages

- `flame` ^1.29.0 -- Game engine
- `flame_audio` ^2.1.0 -- Audio management

## Procedural Spawning

### Obstacles
An `ObstaclePool` recycles `ObstacleComponent` objects. Obstacles are spawned ahead of the player at dynamically adjusted gaps that decrease as speed increases. Types include barriers (orange/white striped), cones, crates, and boxes. 1-2 lanes are occupied per spawn. Obstacles behind the player are deactivated for reuse.

### Coins
A `CoinPool` manages coin recycling. Three spawn patterns are used: single coin, line (3 in a row), and arc (staircase). Coins rotate continuously and bob up and down. Collection triggers a particle burst, sound effect, and score increment.

### Environment
Trees and rocks are spawned on both sides of the road with randomized spacing. The sky uses a gradient with parallax mountain layers and a subtle starfield.

## Lane Movement

The player has a target lane (0, 1, 2) with smooth interpolation between positions. The 3D camera follows the player's lane offset, creating a subtle tracking effect. Lane width is 2.0 world units.

## Performance

- Object pooling for obstacles, coins, and particles
- Only active, visible objects are rendered
- Objects behind the camera are culled
- All visuals are drawn with primitive shapes -- no texture assets

## Setup

```bash
flutter pub get
flutter run
```

Audio files should be placed in `assets/audio/` directory (bgm.mp3, jump.wav, coin.wav, crash.wav, click.wav).
