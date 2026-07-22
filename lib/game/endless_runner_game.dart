import 'dart:math';
import 'dart:ui' show Canvas, Offset, Paint, Rect, Size, RRect, Radius, Path, PaintingStyle;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import 'utils/constants.dart';
import 'utils/math_utils.dart';
import 'utils/game_camera.dart';
import 'systems/input_system.dart';
import 'systems/scoring_system.dart';
import 'systems/difficulty_system.dart';
import 'systems/collision_system.dart';
import 'components/player/player_component.dart';
import 'components/world/road_component.dart';
import 'components/world/environment_component.dart';
import 'components/world/parallax_background.dart';
import 'components/obstacles/obstacle_component.dart';
import 'components/coins/coin_component.dart';
import 'components/particles/particle_system.dart';
import 'audio/audio_manager.dart';

enum GameState { menu, playing, paused, gameOver, settings }

class EndlessRunnerGame extends FlameGame {
  final InputSystem inputSystem = InputSystem();
  final ScoringSystem scoringSystem = ScoringSystem();
  late DifficultySystem difficultySystem;
  final CollisionSystem collisionSystem = CollisionSystem();

  late PlayerComponent player;
  late RoadComponent road;
  late EnvironmentComponent environment;
  late ParallaxBackground background;
  late ObstaclePool obstaclePool;
  late CoinPool coinPool;
  late ParticleSystem particleSystem;

  late GameCamera gameCamera;
  late AudioManager audioManager;

  GameState _state = GameState.playing;
  double _slowMotionTimer = 0;
  bool _isSlowMotion = false;
  bool _isNewHighScore = false;
  bool _started = false;

  void Function(GameState)? onStateChanged;

  GameState get state => _state;
  bool get isSlowMotion => _isSlowMotion;
  bool get isNewHighScore => _isNewHighScore;

  EndlessRunnerGame() {
    debugMode = false;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    player = PlayerComponent();
    road = RoadComponent();
    environment = EnvironmentComponent();
    background = ParallaxBackground();
    obstaclePool = ObstaclePool();
    coinPool = CoinPool();
    particleSystem = ParticleSystem();
    gameCamera = GameCamera();
    difficultySystem = DifficultySystem();
    audioManager = AudioManager();

    await audioManager.init();
    _initGame();
  }

  void _initGame() {
    player.reset();
    scoringSystem.reset();
    difficultySystem.reset();
    obstaclePool.reset();
    coinPool.reset();
    environment.reset();
    particleSystem.clear();
    _slowMotionTimer = 0;
    _isSlowMotion = false;
    _isNewHighScore = false;
    gameCamera = GameCamera();
    _started = true;
    onStateChanged?.call(GameState.playing);
    audioManager.startBgm();
  }

  void startGame() {
    player.reset();
    scoringSystem.reset();
    difficultySystem.reset();
    obstaclePool.reset();
    coinPool.reset();
    environment.reset();
    particleSystem.clear();
    _slowMotionTimer = 0;
    _isSlowMotion = false;
    _isNewHighScore = false;
    gameCamera = GameCamera();

    _state = GameState.playing;
    onStateChanged?.call(GameState.playing);
    audioManager.startBgm();
  }

  void pauseGame() {
    _state = GameState.paused;
    onStateChanged?.call(GameState.paused);
    audioManager.stopBgm();
  }

  void resumeGame() {
    _state = GameState.playing;
    onStateChanged?.call(GameState.playing);
    audioManager.startBgm();
  }

  void gameOver() {
    _state = GameState.gameOver;
    onStateChanged?.call(GameState.gameOver);
    audioManager.stopBgm();
    _isNewHighScore = scoringSystem.score > scoringSystem.highScore;
    scoringSystem.getAndUpdateHighScore();
  }

  void goToMenu() {
    _state = GameState.menu;
    onStateChanged?.call(GameState.menu);
    audioManager.stopBgm();
  }

  void goToSettings() {
    _state = GameState.settings;
    onStateChanged?.call(GameState.settings);
  }

  Size _makeScreenSize() => Size(canvasSize.x, canvasSize.y);

  @override
  void update(double dt) {
    super.update(dt);
    if (!_started || _state != GameState.playing) return;

    if (_isSlowMotion) {
      dt *= GameConstants.slowMotionFactor;
      _slowMotionTimer -= dt / GameConstants.slowMotionFactor;
      if (_slowMotionTimer <= 0) {
        _isSlowMotion = false;
        _slowMotionTimer = 0;
      }
    }

    difficultySystem.update(dt);
    obstaclePool.setGaps(
      difficultySystem.obstacleMinGap,
      difficultySystem.obstacleMaxGap,
    );

    final speed = difficultySystem.currentSpeed;

    final action = inputSystem.getAction(dt);
    if (action != null) {
      switch (action) {
        case PlayerAction.moveLeft:
          player.moveLeft();
          break;
        case PlayerAction.moveRight:
          player.moveRight();
          break;
        case PlayerAction.jump:
          if (player.state != PlayerState.jumping &&
              player.state != PlayerState.dead) {
            player.jump();
            particleSystem.emitJumpParticles(
              canvasSize.x / 2,
              canvasSize.y * 0.7,
              10,
            );
            audioManager.playJump();
          }
          break;
        case PlayerAction.slide:
          if (player.state != PlayerState.sliding &&
              player.state != PlayerState.dead) {
            player.slide();
          }
          break;
      }
    }
    player.update(dt, speed);

    scoringSystem.addDistance(speed * dt);

    road.update(player.z, GameConstants.spawnLookAhead);
    environment.update(player.z, GameConstants.spawnLookAhead);

    obstaclePool.spawn(player.z, GameConstants.spawnLookAhead);
    obstaclePool.recycle(player.z, 10.0);

    final newCoins = coinPool.spawn(player.z, GameConstants.spawnLookAhead);
    coinPool.recycle(player.z, 10.0);

    for (final coin in newCoins) {
      coin.update(dt);
    }

    if (player.state == PlayerState.running && !player.isSliding) {
      if ((sin(player.bobPhase * 2.0)).abs() < 0.3) {
        particleSystem.emitDust(
          canvasSize.x * 0.3 + sin(player.bobPhase) * 20,
          canvasSize.y * 0.75,
          2,
        );
      }
    }

    if (player.state != PlayerState.dead) {
      _checkCollisions();
    }

    if (player.state == PlayerState.dead) {
      particleSystem.emitDeathParticles(
        canvasSize.x / 2,
        canvasSize.y * 0.5,
        3,
      );
      if (player.deathTimer > 1.5) {
        gameOver();
      }
    }

    gameCamera.update(
      dt,
      player.currentLane / GameConstants.laneWidth,
      player.z,
    );

    particleSystem.update(dt);
  }

  void _checkCollisions() {
    for (final obs in obstaclePool.all) {
      if (!obs.active) continue;
      if (obs.z - player.z > 3) continue;
      if (obs.z - player.z < -2) continue;

      if (collisionSystem.checkPlayerObstacleCollision(player, obs)) {
        _triggerCrash();
        return;
      }
    }

    for (final coin in coinPool.all) {
      if (!coin.active) continue;
      if (coin.z - player.z > 3) continue;

      if (collisionSystem.checkPlayerCoinCollection(player, coin)) {
        coin.deactivate();
        scoringSystem.addCoin();

        final coinScreenPos = gameCamera.project(
          Vec3(coin.x, 1.0, coin.z),
          _makeScreenSize(),
        );
        if (coinScreenPos != null) {
          particleSystem.emitCoinSparkle(
            coinScreenPos.dx,
            coinScreenPos.dy,
            12,
          );
        }
        audioManager.playCoin();
      }
    }
  }

  void _triggerCrash() {
    player.die();
    _isSlowMotion = true;
    _slowMotionTimer = GameConstants.slowMotionDuration;
    particleSystem.emitDeathParticles(
      canvasSize.x / 2,
      canvasSize.y * 0.5,
      30,
    );
    audioManager.playCrash();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final screenSize = _makeScreenSize();
    background.render(canvas, screenSize, gameCamera.z);

    if (_state == GameState.playing || _state == GameState.paused) {
      _renderGameWorld(canvas);
    }
  }

  void _renderGameWorld(Canvas canvas) {
    final screenSize = _makeScreenSize();

    road.render(canvas, gameCamera, screenSize);
    environment.render(canvas, gameCamera, screenSize);

    for (final obs in obstaclePool.all) {
      if (!obs.active) continue;
      _renderObstacle(canvas, obs);
    }

    for (final coin in coinPool.all) {
      if (!coin.active) continue;
      _renderCoin(canvas, coin);
    }

    _renderPenguin(canvas);
    particleSystem.render(canvas);
  }

  void _renderObstacle(Canvas canvas, ObstacleComponent obstacle) {
    final screenSize = _makeScreenSize();
    final pos = gameCamera.project(
      Vec3(obstacle.x, obstacle.y + obstacle.height / 2, obstacle.z),
      screenSize,
    );
    if (pos == null) return;

    final scale = gameCamera.getScale(obstacle.z);
    final w = obstacle.width * 60 * scale;
    final h = obstacle.height * 60 * scale;
    final wClamped = w.clamp(4.0, 120.0);
    final hClamped = h.clamp(4.0, 120.0);

    final rect = Rect.fromCenter(
      center: pos,
      width: wClamped,
      height: hClamped,
    );

    if (obstacle.type == ObstacleType.barrier) {
      // ─── Orange & White striped barrier ───
      // Base orange block
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(4)),
        Paint()..color = GameConstants.coneColor,
      );

      // White diagonal stripes
      final stripeWidth = wClamped * 0.25;
      final stripePaint = Paint()..color = Colors.white.withValues(alpha: 0.85);
      for (int i = -2; i < 8; i++) {
        final x1 = pos.dx - wClamped / 2 + i * stripeWidth;
        final y1 = pos.dy - hClamped / 2;
        final x2 = x1 + stripeWidth * 0.5;
        final y2 = pos.dy + hClamped / 2;
        final x3 = x2 + stripeWidth * 0.5;
        final y3 = y2;
        final x4 = x1 + stripeWidth * 0.5;
        final y4 = y1;

        final stripe = Path()
          ..moveTo(x1, y1)
          ..lineTo(x2, y2)
          ..lineTo(x3, y3)
          ..lineTo(x4, y4)
          ..close();
        canvas.drawPath(stripe, stripePaint);
      }

      // Border
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(4)),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = GameConstants.coneColor.withValues(alpha: 0.6)
          ..strokeWidth = 2,
      );
    } else {
      // ─── Other obstacles (solid gradient) ───
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(w * 0.1)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [obstacle.color, obstacle.secondaryColor],
          ).createShader(rect),
      );

      final highlightRect = Rect.fromCenter(
        center: Offset(pos.dx, pos.dy - h * 0.35),
        width: w * 0.7,
        height: h * 0.15,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(highlightRect, Radius.circular(w * 0.05)),
        Paint()..color = Colors.white.withValues(alpha: 0.2),
      );
    }
  }

  void _renderCoin(Canvas canvas, CoinComponent coin) {
    final screenSize = _makeScreenSize();
    final pos = gameCamera.project(
      Vec3(coin.x, coin.y, coin.z),
      screenSize,
    );
    if (pos == null) return;

    final scale = gameCamera.getScale(coin.z) * coin.scale;
    final radius = (15 * scale).clamp(3.0, 30.0);

    canvas.drawCircle(
      pos,
      radius * 1.5,
      Paint()
        ..color = Colors.amber.withValues(alpha: 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    final rotation = coin.rotationAngle;
    final stretchX = cos(rotation).abs();
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(rotation);

    final coinRect = Rect.fromCenter(
      center: Offset.zero,
      width: radius * 2 * stretchX.clamp(0.3, 1.0),
      height: radius * 2,
    );

    canvas.drawOval(
      coinRect,
      Paint()..color = Colors.amber,
    );

    final innerRect = Rect.fromCenter(
      center: Offset.zero,
      width: radius * 1.0 * stretchX.clamp(0.3, 1.0),
      height: radius * 1.0,
    );
    canvas.drawOval(
      innerRect,
      Paint()..color = Colors.yellow.shade50,
    );

    canvas.restore();
  }

  // ─── 🐧 Penguin character ───

  void _renderPenguin(Canvas canvas) {
    final screenSize = _makeScreenSize();
    final pos = gameCamera.project(
      Vec3(
        player.currentLane,
        player.y + player.height / 2 + 0.4,
        player.z,
      ),
      screenSize,
    );
    if (pos == null) return;

    final scale = gameCamera.getScale(player.z);
    final w = GameConstants.playerWidth * 60 * scale;
    final h = player.height * 60 * scale;

    canvas.save();
    canvas.translate(pos.dx, pos.dy);

    if (player.state == PlayerState.dead) {
      canvas.rotate(player.rotationAngle);
    }

    final wc = w.clamp(10.0, 60.0);
    final hc = h.clamp(10.0, 100.0);
    final runBob = (player.state == PlayerState.running && !player.isSliding)
        ? sin(player.bobPhase)
        : 0.0;
    final bobY = runBob * 2.0;

    // ─── Orange feet ───
    if (player.state == PlayerState.running && !player.isSliding) {
      final legSwing = sin(player.bobPhase) * 3.0;
      for (final side in [-1.0, 1.0]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(side * wc * 0.25 + legSwing * side, hc * 0.38),
            width: wc * 0.22,
            height: wc * 0.12,
          ),
          Paint()..color = GameConstants.penguinFeet,
        );
      }
    } else {
      for (final side in [-1.0, 1.0]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(side * wc * 0.25, hc * 0.38),
            width: wc * 0.22,
            height: wc * 0.12,
          ),
          Paint()..color = GameConstants.penguinFeet,
        );
      }
    }

    // ─── Body (tall dark oval) ───
    final bodyRect = Rect.fromCenter(
      center: Offset(0, bobY * 0.3),
      width: wc * 0.72,
      height: hc * 0.78,
    );
    canvas.drawOval(
      bodyRect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.3),
          radius: 0.8,
          colors: [
            GameConstants.penguinBodyLight,
            GameConstants.penguinBody,
          ],
        ).createShader(bodyRect),
    );

    // ─── White belly ───
    final bellyRect = Rect.fromCenter(
      center: Offset(0, bobY * 0.3 + hc * 0.05),
      width: wc * 0.50,
      height: hc * 0.52,
    );
    canvas.drawOval(
      bellyRect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.2),
          radius: 0.7,
          colors: [
            GameConstants.penguinBelly,
            GameConstants.penguinBelly.withValues(alpha: 0.85),
          ],
        ).createShader(bellyRect),
    );

    if (!player.isSliding) {
      // ─── Head ───
      final headY = -hc * 0.33 + bobY * 0.3;
      final hr = wc * 0.26;

      canvas.drawCircle(
        Offset(0, headY + 1),
        hr,
        Paint()..color = GameConstants.penguinBody,
      );

      canvas.drawCircle(
        Offset(0, headY),
        hr,
        Paint()..color = GameConstants.penguinBody,
      );

      final facePath = Path()
        ..addOval(Rect.fromCenter(
          center: Offset(0, headY - hr * 0.05),
          width: hr * 1.3,
          height: hr * 0.85,
        ));
      canvas.drawPath(
        facePath,
        Paint()..color = GameConstants.penguinBelly.withValues(alpha: 0.9),
      );

      final eyeY = headY - hr * 0.08;
      for (final side in [-1.0, 1.0]) {
        canvas.drawCircle(
          Offset(side * hr * 0.32, eyeY),
          hr * 0.22,
          Paint()..color = GameConstants.penguinEye,
        );
        canvas.drawCircle(
          Offset(side * hr * 0.32, eyeY),
          hr * 0.12,
          Paint()..color = GameConstants.penguinPupil,
        );
        canvas.drawCircle(
          Offset(side * hr * 0.32 - hr * 0.04, eyeY - hr * 0.06),
          hr * 0.05,
          Paint()..color = Colors.white.withValues(alpha: 0.8),
        );
      }

      final beakPath = Path()
        ..moveTo(-hr * 0.2, headY + hr * 0.2)
        ..lineTo(hr * 0.2, headY + hr * 0.2)
        ..lineTo(0, headY + hr * 0.5)
        ..close();
      canvas.drawPath(
        beakPath,
        Paint()..color = GameConstants.penguinBeak,
      );

      canvas.drawPath(
        Path()
          ..moveTo(-hr * 0.1, headY + hr * 0.23)
          ..lineTo(hr * 0.1, headY + hr * 0.23)
          ..lineTo(0, headY + hr * 0.32)
          ..close(),
        Paint()..color = GameConstants.penguinBeak.withValues(alpha: 0.7),
      );

      final wingSwing = (player.state == PlayerState.running)
          ? sin(player.bobPhase) * 3.0
          : 0.0;
      for (final side in [-1.0, 1.0]) {
        final wingRect = Rect.fromCenter(
          center: Offset(
            side * wc * 0.52,
            bobY * 0.3 + wingSwing * side * 0.3,
          ),
          width: wc * 0.2,
          height: hc * 0.28,
        );
        canvas.drawOval(
          wingRect,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                GameConstants.penguinBody,
                GameConstants.penguinBodyLight,
              ],
            ).createShader(wingRect),
        );
      }
    }

    canvas.restore();

    final shadowPos = gameCamera.project(
      Vec3(player.currentLane, -0.1, player.z),
      _makeScreenSize(),
    );
    if (shadowPos != null && player.state != PlayerState.dead) {
      final shadowScale = gameCamera.getScale(player.z);
      final shadowRadius = (15 * shadowScale).clamp(3.0, 25.0);
      canvas.drawCircle(
        shadowPos,
        shadowRadius,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }
  }
}
