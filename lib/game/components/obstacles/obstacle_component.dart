import 'dart:math';
import 'dart:ui';

import '../../utils/constants.dart';

enum ObstacleType { barrier, cone, crate, box }

class ObstacleComponent {
  final ObstacleType type;
  double x;
  double z;
  double y;
  late double _width;
  late double _depth;
  late double _height;
  bool _active;

  ObstacleComponent({
    required this.type,
    required this.x,
    required this.z,
  })  : y = 0,
        _active = true {
    switch (type) {
      case ObstacleType.barrier:
        _width = 2.0;
        _depth = 0.4;
        _height = 1.2;
        break;
      case ObstacleType.cone:
        _width = 0.6;
        _depth = 0.6;
        _height = 0.8;
        break;
      case ObstacleType.crate:
        _width = 0.8;
        _depth = 0.8;
        _height = 0.8;
        break;
      case ObstacleType.box:
        _width = 1.0;
        _depth = 1.0;
        _height = 1.0;
        break;
    }
  }

  double get width => _width;
  double get depth => _depth;
  double get height => _height;
  bool get active => _active;

  void deactivate() => _active = false;
  void activate() => _active = true;

  Color get color {
    switch (type) {
      case ObstacleType.barrier:
        return GameConstants.barrierColor;
      case ObstacleType.cone:
        return GameConstants.coneColor;
      case ObstacleType.crate:
        return GameConstants.crateColor;
      case ObstacleType.box:
        return GameConstants.boxColor;
    }
  }

  Color get secondaryColor {
    switch (type) {
      case ObstacleType.barrier:
        return const Color(0xFFc62828);
      case ObstacleType.cone:
        return const Color(0xFFF57C00);
      case ObstacleType.crate:
        return const Color(0xFF6D4C41);
      case ObstacleType.box:
        return const Color(0xFF5D4037);
    }
  }
}

class ObstaclePool {
  final List<ObstacleComponent> _obstacles = [];
  final Random _random = Random();
  double _lastSpawnZ = 0;
  double _minGap = GameConstants.obstacleMinGap;
  double _maxGap = GameConstants.obstacleMaxGap;

  List<ObstacleComponent> get all => _obstacles;
  List<ObstacleComponent> get active =>
      _obstacles.where((o) => o.active).toList();

  void setGaps(double minGap, double maxGap) {
    _minGap = minGap;
    _maxGap = maxGap;
  }

  ObstacleComponent? _getInactive() {
    for (final obs in _obstacles) {
      if (!obs.active) return obs;
    }
    return null;
  }

  List<ObstacleComponent> spawn(double playerZ, double lookAhead) {
    final newObstacles = <ObstacleComponent>[];
    final spawnEnd = playerZ + lookAhead;

    while (_lastSpawnZ < spawnEnd) {
      final gap = _minGap + _random.nextDouble() * (_maxGap - _minGap);
      _lastSpawnZ += gap;

      final laneCount = _random.nextInt(2) + 1;
      final lanes = <int>{};
      while (lanes.length < laneCount) {
        lanes.add(_random.nextInt(3));
      }

      for (final lane in lanes) {
        final types = ObstacleType.values;
        final type = types[_random.nextInt(types.length)];

        final obstacle = _getInactive();
        if (obstacle != null) {
          obstacle.x = (lane - 1) * GameConstants.laneWidth;
          obstacle.z = _lastSpawnZ;
          obstacle.activate();
          newObstacles.add(obstacle);
        } else {
          final newObs = ObstacleComponent(
            type: type,
            x: (lane - 1) * GameConstants.laneWidth,
            z: _lastSpawnZ,
          );
          _obstacles.add(newObs);
          newObstacles.add(newObs);
        }
      }
    }

    return newObstacles;
  }

  void recycle(double playerZ, double recycleDistance) {
    for (final obs in _obstacles) {
      if (obs.active && obs.z < playerZ - recycleDistance) {
        obs.deactivate();
      }
    }
  }

  void reset() {
    for (final obs in _obstacles) {
      obs.deactivate();
    }
    _lastSpawnZ = GameConstants.obstacleSpawnDistance;
  }
}
