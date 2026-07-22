import 'dart:math';

import '../utils/constants.dart';
import '../components/player/player_component.dart';
import '../components/obstacles/obstacle_component.dart';
import '../components/coins/coin_component.dart';

class CollisionSystem {
  bool checkPlayerObstacleCollision(
      PlayerComponent player, ObstacleComponent obstacle) {
    // Simple AABB collision in 3D space
    final px = player.currentLane * GameConstants.laneWidth;
    final pz = player.z;
    final py = player.y;

    final ox = obstacle.x;
    final oz = obstacle.z;
    final oy = obstacle.y;
    final ow = obstacle.width;
    final od = obstacle.depth;
    final oh = obstacle.height;

    // Check lane (x-axis)
    if ((px - ox).abs() > (GameConstants.playerWidth / 2 + ow / 2)) {
      return false;
    }

    // Check depth (z-axis)
    if ((pz - oz).abs() > (GameConstants.playerDepth / 2 + od / 2)) {
      return false;
    }

    // Check height (y-axis) - player can jump over obstacles
    if ((py - oy).abs() > (GameConstants.playerHeight / 2 + oh / 2)) {
      return false;
    }

    return true;
  }

  bool checkPlayerCoinCollection(
      PlayerComponent player, CoinComponent coin) {
    final px = player.currentLane * GameConstants.laneWidth;
    final pz = player.z;

    final cx = coin.x;
    final cz = coin.z;

    final dx = px - cx;
    final dz = pz - cz;
    final dist = sqrt(dx * dx + dz * dz);

    return dist < GameConstants.playerWidth * 2;
  }
}
