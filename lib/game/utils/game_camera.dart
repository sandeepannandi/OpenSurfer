import 'dart:math';
import 'dart:ui';

import 'constants.dart';
import 'math_utils.dart';

class GameCamera {
  double z;
  double laneOffset;
  double yOffset;
  double _targetLaneOffset;

  GameCamera()
      : z = 0,
        laneOffset = 0,
        yOffset = GameConstants.cameraYOffset,
        _targetLaneOffset = 0;

  void update(double dt, double playerLane, double playerZ) {
    final targetZ = playerZ - GameConstants.cameraZOffset;
    z += (targetZ - z) * GameConstants.cameraFollowSpeed * dt;

    _targetLaneOffset = playerLane * GameConstants.laneWidth;
    laneOffset += (_targetLaneOffset - laneOffset) *
        GameConstants.cameraLaneSmooth * dt;
  }

  Offset? project(Vec3 worldPos, Size screenSize) {
    final dx = worldPos.x - laneOffset;
    final dy = worldPos.y - yOffset;
    final dz = worldPos.z - z;

    if (dz <= 0.1) return null;

    final aspect = screenSize.width / screenSize.height;
    final fov = GameConstants.perspectiveFov;
    final focalLength = (screenSize.height / 2) / tan(fov / 2);

    final sx = dx * focalLength / dz * aspect + screenSize.width / 2;
    final sy = -dy * focalLength / dz + screenSize.height / 2;

    return Offset(sx, sy);
  }

  double getScale(double worldZ) {
    final dz = worldZ - z;
    if (dz <= 0.1) return 0;
    final fov = GameConstants.perspectiveFov;
    return 1.0 / (dz * tan(fov / 2));
  }
}
