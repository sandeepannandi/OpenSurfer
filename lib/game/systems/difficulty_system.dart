import '../utils/constants.dart';

class DifficultySystem {
  double _currentSpeed;
  double _elapsedTime;
  double _nextSpeedIncrease;
  double _obstacleMinGap;
  double _obstacleMaxGap;

  DifficultySystem()
      : _currentSpeed = GameConstants.initialSpeed,
        _elapsedTime = 0,
        _nextSpeedIncrease = GameConstants.speedIncrementInterval,
        _obstacleMinGap = GameConstants.obstacleMinGap,
        _obstacleMaxGap = GameConstants.obstacleMaxGap;

  double get currentSpeed => _currentSpeed;
  double get obstacleMinGap => _obstacleMinGap;
  double get obstacleMaxGap => _obstacleMaxGap;
  double get elapsedTime => _elapsedTime;

  void update(double dt) {
    _elapsedTime += dt;
    _nextSpeedIncrease -= dt;

    if (_nextSpeedIncrease <= 0) {
      _currentSpeed = (_currentSpeed + GameConstants.speedIncrement)
          .clamp(0, GameConstants.maxSpeed);
      _nextSpeedIncrease = GameConstants.speedIncrementInterval;

      // Gradually reduce gaps as speed increases
      final progress = (_currentSpeed - GameConstants.initialSpeed) /
          (GameConstants.maxSpeed - GameConstants.initialSpeed);
      _obstacleMinGap = GameConstants.obstacleMinGap - progress * 3.0;
      _obstacleMaxGap = GameConstants.obstacleMaxGap - progress * 5.0;

      _obstacleMinGap = _obstacleMinGap.clamp(4.0, GameConstants.obstacleMinGap);
      _obstacleMaxGap = _obstacleMaxGap.clamp(6.0, GameConstants.obstacleMaxGap);
    }
  }

  void reset() {
    _currentSpeed = GameConstants.initialSpeed;
    _elapsedTime = 0;
    _nextSpeedIncrease = GameConstants.speedIncrementInterval;
    _obstacleMinGap = GameConstants.obstacleMinGap;
    _obstacleMaxGap = GameConstants.obstacleMaxGap;
  }
}
