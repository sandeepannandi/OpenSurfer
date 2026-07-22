import 'dart:math';

import '../../utils/constants.dart';

class CoinComponent {
  double x;
  double z;
  double y;
  double _rotationAngle;
  double _scale;
  bool _active;
  double _spawnTime;

  CoinComponent({
    required this.x,
    required this.z,
  })  : y = 1.0,
        _rotationAngle = 0,
        _scale = 1.0,
        _active = true,
        _spawnTime = 0;

  bool get active => _active;
  double get rotationAngle => _rotationAngle;
  double get scale => _scale;
  double get spawnTime => _spawnTime;

  void deactivate() => _active = false;
  void activate() {
    _active = true;
    _rotationAngle = 0;
  }

  void update(double dt) {
    if (!_active) return;
    _spawnTime += dt;
    _rotationAngle += dt * 3.0;
    _scale = 1.0 + sin(_spawnTime * 2.0) * 0.05;
  }
}

class CoinPool {
  final List<CoinComponent> _coins = [];
  final Random _random = Random();
  double _lastSpawnZ = GameConstants.coinSpawnDistance;

  List<CoinComponent> get all => _coins;
  List<CoinComponent> get active =>
      _coins.where((c) => c.active).toList();

  CoinComponent? _getInactive() {
    for (final coin in _coins) {
      if (!coin.active) return coin;
    }
    return null;
  }

  List<CoinComponent> spawn(double playerZ, double lookAhead) {
    final newCoins = <CoinComponent>[];
    final spawnEnd = playerZ + lookAhead;

    while (_lastSpawnZ < spawnEnd) {
      _lastSpawnZ += 2.0 + _random.nextDouble() * 4.0;

      final pattern = _random.nextInt(3);
      switch (pattern) {
        case 0:
          _spawnCoinAt(_lastSpawnZ, _random.nextInt(3) - 1, newCoins);
          break;
        case 1:
          final lane = _random.nextInt(3) - 1;
          for (int i = 0; i < 3; i++) {
            _spawnCoinAt(_lastSpawnZ + i * 1.5, lane, newCoins);
          }
          break;
        case 2:
          for (int i = -1; i <= 1; i++) {
            _spawnCoinAt(_lastSpawnZ + i.abs() * 1.0, i, newCoins);
          }
          break;
      }
    }

    return newCoins;
  }

  void _spawnCoinAt(double z, int lane, List<CoinComponent> newCoins) {
    final coin = _getInactive();
    if (coin != null) {
      coin.x = lane * GameConstants.laneWidth;
      coin.z = z;
      coin.activate();
      newCoins.add(coin);
    } else {
      final newCoin = CoinComponent(
        x: lane * GameConstants.laneWidth,
        z: z,
      );
      _coins.add(newCoin);
      newCoins.add(newCoin);
    }
  }

  void recycle(double playerZ, double recycleDistance) {
    for (final coin in _coins) {
      if (coin.active && coin.z < playerZ - recycleDistance) {
        coin.deactivate();
      }
    }
  }

  void reset() {
    for (final coin in _coins) {
      coin.deactivate();
    }
    _lastSpawnZ = GameConstants.coinSpawnDistance;
  }
}
