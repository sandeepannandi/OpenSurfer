import 'dart:math';

import '../../utils/constants.dart';

enum PlayerState { running, jumping, sliding, dead }

enum PlayerAction { moveLeft, moveRight, jump, slide }

class PlayerComponent {
  int _lane;
  double _z;
  double _y;
  double _verticalVelocity;
  double _currentLane;
  PlayerState _state;
  double _stateTimer;
  double _deathTimer;
  double _rotationAngle;
  double _bobPhase;
  bool _isSliding;

  PlayerComponent()
      : _lane = 1,
        _z = 0,
        _y = 0,
        _verticalVelocity = 0,
        _currentLane = 1,
        _state = PlayerState.running,
        _stateTimer = 0,
        _deathTimer = 0,
        _rotationAngle = 0,
        _bobPhase = 0,
        _isSliding = false;

  int get lane => _lane;
  double get z => _z;
  double get y => _y;
  double get currentLane => _currentLane;
  PlayerState get state => _state;
  double get stateTimer => _stateTimer;
  double get deathTimer => _deathTimer;
  double get rotationAngle => _rotationAngle;
  double get bobPhase => _bobPhase;
  bool get isSliding => _isSliding;
  bool get isDead => _state == PlayerState.dead;

  double get height => _isSliding
      ? GameConstants.playerHeight * 0.5
      : GameConstants.playerHeight;

  void moveLeft() {
    if (_state == PlayerState.dead) return;
    _lane = (_lane - 1).clamp(0, 2);
    _rotationAngle = -0.3;
  }

  void moveRight() {
    if (_state == PlayerState.dead) return;
    _lane = (_lane + 1).clamp(0, 2);
    _rotationAngle = 0.3;
  }

  void jump() {
    if (_state == PlayerState.dead) return;
    if (_state == PlayerState.jumping) return;
    if (_isSliding) return;

    _state = PlayerState.jumping;
    _verticalVelocity = GameConstants.jumpVelocity;
    _stateTimer = 0;
  }

  void slide() {
    if (_state == PlayerState.dead) return;
    if (_state == PlayerState.jumping) return;

    _state = PlayerState.sliding;
    _isSliding = true;
    _stateTimer = 0;
  }

  void die() {
    if (_state == PlayerState.dead) return;
    _state = PlayerState.dead;
    _deathTimer = 0;
    _verticalVelocity = 3.0;
  }

  void update(double dt, double speed) {
    if (_state == PlayerState.dead) {
      _deathTimer += dt;
      _z += speed * 0.5 * dt;
      _verticalVelocity += GameConstants.gravity * dt;
      _y += _verticalVelocity * dt;
      _rotationAngle += dt * 8;
      return;
    }

    _z += speed * dt;
    _bobPhase += dt * speed * 0.3;

    final targetWorldLane = (_lane - 1) * GameConstants.laneWidth;
    _currentLane +=
        (targetWorldLane - _currentLane) * GameConstants.laneChangeSpeed * dt;

    _rotationAngle += (0 - _rotationAngle) * 5 * dt;

    switch (_state) {
      case PlayerState.jumping:
        _stateTimer += dt;
        _verticalVelocity += GameConstants.gravity * dt;
        _y += _verticalVelocity * dt;
        if (_y <= 0) {
          _y = 0;
          _verticalVelocity = 0;
          _state = PlayerState.running;
          _stateTimer = 0;
        }
        break;

      case PlayerState.sliding:
        _stateTimer += dt;
        if (_stateTimer >= GameConstants.slideDuration) {
          _isSliding = false;
          _state = PlayerState.running;
          _stateTimer = 0;
        }
        break;

      case PlayerState.running:
        _y = 0;
        break;

      default:
        break;
    }
  }

  void reset() {
    _lane = 1;
    _z = 0;
    _y = 0;
    _verticalVelocity = 0;
    _currentLane = 0;
    _state = PlayerState.running;
    _stateTimer = 0;
    _deathTimer = 0;
    _rotationAngle = 0;
    _bobPhase = 0;
    _isSliding = false;
  }
}
