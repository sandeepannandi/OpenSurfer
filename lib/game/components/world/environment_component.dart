import 'dart:math';
import 'dart:ui';

import '../../utils/constants.dart';
import '../../utils/math_utils.dart';
import '../../utils/game_camera.dart';

enum EnvObjectType { tree, rock }

class EnvironmentObject {
  final EnvObjectType type;
  double x;
  double z;
  bool active;

  EnvironmentObject({
    required this.type,
    required this.x,
    required this.z,
    this.active = true,
  });

  Color get color {
    switch (type) {
      case EnvObjectType.tree:
        return GameConstants.treeTopColor;
      case EnvObjectType.rock:
        return GameConstants.rockColor;
    }
  }

  Color get secondaryColor {
    switch (type) {
      case EnvObjectType.tree:
        return GameConstants.treeTrunkColor;
      case EnvObjectType.rock:
        return GameConstants.rockColor.withValues(alpha: 0.8);
    }
  }

  double get height {
    switch (type) {
      case EnvObjectType.tree:
        return 3.0;
      case EnvObjectType.rock:
        return 0.8;
    }
  }

  double get width {
    switch (type) {
      case EnvObjectType.tree:
        return 2.0;
      case EnvObjectType.rock:
        return 0.6;
    }
  }
}

class EnvironmentComponent {
  final List<EnvironmentObject> _objects = [];
  final Random _random = Random();
  double _lastSpawnZ = 10.0;
  static const double spawnInterval = 3.0;

  void update(double playerZ, double lookAhead) {
    final spawnEnd = playerZ + lookAhead;

    while (_lastSpawnZ < spawnEnd) {
      _lastSpawnZ += spawnInterval + _random.nextDouble() * 4.0;

      // Spawn objects on both sides
      for (final side in [-1, 1]) {
        final laneOffset = side * (GameConstants.roadWidth / 2 + 1.0 +
            _random.nextDouble() * 3.0);
        final type =
            _random.nextDouble() < 0.7 ? EnvObjectType.tree : EnvObjectType.rock;

        _objects.add(EnvironmentObject(
          type: type,
          x: laneOffset,
          z: _lastSpawnZ,
        ));
      }
    }

    // Recycle old objects
    _objects.removeWhere((obj) =>
        !obj.active && obj.z < playerZ - 10.0);
  }

  void render(Canvas canvas, GameCamera camera, Size screenSize) {
    for (final obj in _objects) {
      if (!obj.active) continue;
      if (obj.z < camera.z - 5) continue;
      if (obj.z > camera.z + GameConstants.spawnLookAhead) continue;

      _renderObject(canvas, camera, screenSize, obj);
    }
  }

  void _renderObject(Canvas canvas, GameCamera camera,
      Size screenSize, EnvironmentObject obj) {
    final groundPos = camera.project(Vec3(obj.x, 0, obj.z), screenSize);
    if (groundPos == null) return;

    final scale = camera.getScale(obj.z);
    final objHeight = obj.height * 100 * scale;
    final objWidth = obj.width * 100 * scale;

    switch (obj.type) {
      case EnvObjectType.tree:
        _renderTree(canvas, groundPos, objWidth, objHeight);
        break;
      case EnvObjectType.rock:
        _renderRock(canvas, groundPos, objWidth, objHeight);
        break;
    }
  }

  void _renderTree(Canvas canvas, Offset ground, double width, double height) {
    final trunkWidth = width * 0.2;
    final trunkHeight = height * 0.4;

    // Trunk
    final trunkRect = Rect.fromCenter(
      center: Offset(ground.dx, ground.dy - trunkHeight / 2),
      width: trunkWidth,
      height: trunkHeight,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(trunkRect, const Radius.circular(2)),
      Paint()..color = GameConstants.treeTrunkColor,
    );

    // Foliage (triangle)
    final foliagePath = Path()
      ..moveTo(ground.dx, ground.dy - trunkHeight - height * 0.6)
      ..lineTo(ground.dx - width * 0.5, ground.dy - trunkHeight)
      ..lineTo(ground.dx + width * 0.5, ground.dy - trunkHeight)
      ..close();
    canvas.drawPath(
      foliagePath,
      Paint()..color = GameConstants.treeTopColor,
    );

    // Second foliage layer
    final foliagePath2 = Path()
      ..moveTo(ground.dx, ground.dy - trunkHeight - height * 0.8)
      ..lineTo(ground.dx - width * 0.35, ground.dy - trunkHeight - height * 0.2)
      ..lineTo(ground.dx + width * 0.35, ground.dy - trunkHeight - height * 0.2)
      ..close();
    canvas.drawPath(
      foliagePath2,
      Paint()..color = GameConstants.treeTopColor.withValues(alpha: 0.8),
    );
  }

  void _renderRock(Canvas canvas, Offset ground, double width, double height) {
    final rockPath = Path()
      ..moveTo(ground.dx, ground.dy)
      ..lineTo(ground.dx - width * 0.4, ground.dy - height * 0.3)
      ..lineTo(ground.dx - width * 0.2, ground.dy - height)
      ..lineTo(ground.dx + width * 0.3, ground.dy - height * 0.8)
      ..lineTo(ground.dx + width * 0.5, ground.dy - height * 0.2)
      ..close();

    canvas.drawPath(
      rockPath,
      Paint()
        ..color = GameConstants.rockColor
        ..style = PaintingStyle.fill,
    );
  }

  void reset() {
    _objects.clear();
    _lastSpawnZ = 10.0;
  }
}
