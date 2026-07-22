import '../utils/constants.dart';

class ScoringSystem {
  double _distance;
  int _coins;
  int _highScore;

  ScoringSystem()
      : _distance = 0,
        _coins = 0,
        _highScore = 0;

  double get distance => _distance;
  int get coins => _coins;
  int get score => (_distance * GameConstants.scoreDistanceMultiplier).toInt() +
      _coins * GameConstants.coinScoreValue;
  int get highScore => _highScore;

  void loadHighScore(int score) {
    _highScore = score;
  }

  void addDistance(double delta) {
    _distance += delta;
  }

  void addCoin() {
    _coins++;
  }

  int getAndUpdateHighScore() {
    final finalScore = score;
    if (finalScore > _highScore) {
      _highScore = finalScore;
    }
    return _highScore;
  }

  void reset() {
    _distance = 0;
    _coins = 0;
  }
}
