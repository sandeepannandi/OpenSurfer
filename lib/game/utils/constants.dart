import 'dart:ui';

class GameConstants {
  GameConstants._();

  // World dimensions
  static const double roadWidth = 6.0;
  static const double laneWidth = 2.0;
  static const double roadLength = 100.0;
  static const double perspectiveFov = 0.8;
  static const double cameraHeight = 5.0;
  static const double cameraDistance = 8.0;

  // Player
  static const double playerWidth = 0.8;
  static const double playerHeight = 1.6;
  static const double playerDepth = 0.6;
  static const double jumpVelocity = 7.0;
  static const double gravity = -20.0;
  static const double slideDuration = 0.6;
  static const double laneChangeSpeed = 12.0;

  // Speeds
  static const double initialSpeed = 10.0;
  static const double maxSpeed = 35.0;
  static const double speedIncrement = 0.3;
  static const double speedIncrementInterval = 5.0;

  // Spawning
  static const double obstacleSpawnDistance = 60.0;
  static const double obstacleMinGap = 8.0;
  static const double obstacleMaxGap = 18.0;
  static const double coinSpawnDistance = 40.0;
  static const int maxActiveObstacles = 20;
  static const int maxActiveCoins = 30;
  static const double spawnLookAhead = 80.0;

  // Camera
  static const double cameraFollowSpeed = 4.0;
  static const double cameraZOffset = -12.0;
  static const double cameraYOffset = 6.0;
  static const double cameraLaneSmooth = 6.0;

  // Scoring
  static const double scoreDistanceMultiplier = 1.0;
  static const int coinScoreValue = 10;

  // Physics
  static const double slowMotionDuration = 0.4;
  static const double slowMotionFactor = 0.1;

  // Visual
  static const double roadSegmentLength = 2.0;
  static const int roadSegmentsAhead = 40;
  static const int roadSegmentsBehind = 5;
  static const double environmentSpawnDistance = 50.0;

  // Colors
  static const Color skyTop = Color(0xFF1a1a2e);
  static const Color skyBottom = Color(0xFF16213e);
  static const Color roadColor = Color(0xFF2c2c3a);
  static const Color roadLineColor = Color(0xFF4a4a5a);
  static const Color grassColor = Color(0xFF2d5a27);
  static const Color mountainColor = Color(0xFF3a3a4a);
  static const Color treeTrunkColor = Color(0xFF4a3520);
  static const Color treeTopColor = Color(0xFF2d7a27);
  static const Color rockColor = Color(0xFF5a5a6a);
  static const Color coinColor = Color(0xFFFFD700);
  static const Color coinShineColor = Color(0xFFFFF8E1);
  static const Color obstacleColor = Color(0xFFef5350);
  static const Color barrierColor = Color(0xFFe53935);
  static const Color coneColor = Color(0xFFFF9800);
  static const Color crateColor = Color(0xFF8D6E63);
  static const Color boxColor = Color(0xFF795548);
  static const Color accentColor = Color(0xFF7c4dff);
  static const Color textColor = Color(0xFFF5F5F5);
  static const Color textSecondaryColor = Color(0xFFB0B0C0);
  static const Color glassBg = Color(0x1AFFFFFF);
  static const Color glassBorder = Color(0x33FFFFFF);
  static const Color glassBlur = Color(0x0DFFFFFF);

  // Penguin colors
  static const Color penguinBody = Color(0xFF1a1a2e);
  static const Color penguinBodyLight = Color(0xFF2d2d4a);
  static const Color penguinBelly = Color(0xFFF5F5F5);
  static const Color penguinBeak = Color(0xFFFF9800);
  static const Color penguinFeet = Color(0xFFE65100);
  static const Color penguinEye = Color(0xFFFFFFFF);
  static const Color penguinPupil = Color(0xFF000000);
}
