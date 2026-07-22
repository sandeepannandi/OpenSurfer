import 'dart:ui';

import '../../utils/constants.dart';
import '../../utils/math_utils.dart';
import '../../utils/game_camera.dart';

class RoadSegment {
  final double z;

  RoadSegment(this.z);
}

class RoadComponent {
  final List<RoadSegment> _segments = [];
  double _lastSegmentZ = 0;

  RoadComponent() {
    // Generate initial road segments
    for (int i = 0; i < GameConstants.roadSegmentsAhead; i++) {
      _segments.add(RoadSegment(_lastSegmentZ));
      _lastSegmentZ += GameConstants.roadSegmentLength;
    }
  }

  void update(double playerZ, double lookAhead) {
    final spawnEnd = playerZ + lookAhead;
    final recycleEnd = playerZ - GameConstants.roadSegmentsBehind * GameConstants.roadSegmentLength;

    // Add new segments ahead
    while (_lastSegmentZ < spawnEnd) {
      _segments.add(RoadSegment(_lastSegmentZ));
      _lastSegmentZ += GameConstants.roadSegmentLength;
    }

    // Remove segments behind
    _segments.removeWhere((s) => s.z < recycleEnd);
  }

  void render(Canvas canvas, GameCamera camera, Size screenSize) {
    final halfRoad = GameConstants.roadWidth / 2;

    for (int i = 0; i < _segments.length - 1; i++) {
      final seg = _segments[i];
      final nextSeg = _segments[i + 1];

      // Project the 4 corners of the road segment
      final p1 = camera.project(Vec3(-halfRoad, 0, seg.z), screenSize);
      final p2 = camera.project(Vec3(halfRoad, 0, seg.z), screenSize);
      final p3 = camera.project(Vec3(halfRoad, 0, nextSeg.z), screenSize);
      final p4 = camera.project(Vec3(-halfRoad, 0, nextSeg.z), screenSize);

      if (p1 == null || p2 == null || p3 == null || p4 == null) continue;

      // Draw road surface
      final roadPath = Path()
        ..moveTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..lineTo(p3.dx, p3.dy)
        ..lineTo(p4.dx, p4.dy)
        ..close();

      final segmentIndex = seg.z ~/ GameConstants.roadSegmentLength;
      final isEven = segmentIndex % 2 == 0;
      final paint = Paint()
        ..color = isEven
            ? GameConstants.roadColor
            : GameConstants.roadColor.withValues(alpha: 1.2);

      canvas.drawPath(roadPath, paint);

      // Draw lane lines
      for (int lane = 0; lane < 2; lane++) {
        final laneX = (lane - 0.5) * GameConstants.laneWidth;
        final lp1 = camera.project(Vec3(laneX, 0.02, seg.z), screenSize);
        final lp2 = camera.project(Vec3(laneX, 0.02, nextSeg.z), screenSize);
        if (lp1 == null || lp2 == null) continue;

        // Only draw every other segment for dashed lines
        if (segmentIndex % 3 == 0) {
          final linePaint = Paint()
            ..color = GameConstants.roadLineColor
            ..strokeWidth = 2.0;
          canvas.drawLine(lp1, lp2, linePaint);
        }
      }

      // Draw road edges
      for (final edgeX in [-halfRoad, halfRoad]) {
        final ep1 = camera.project(Vec3(edgeX, 0.01, seg.z), screenSize);
        final ep2 = camera.project(Vec3(edgeX, 0.01, nextSeg.z), screenSize);
        if (ep1 == null || ep2 == null) continue;

        final edgePaint = Paint()
          ..color = const Color(0xFF3a3a4a)
          ..strokeWidth = 3.0;
        canvas.drawLine(ep1, ep2, edgePaint);
      }
    }

    // Draw ground/grass on sides
    _renderGround(canvas, camera, screenSize);
  }

  void _renderGround(Canvas canvas, GameCamera camera, Size screenSize) {
    if (_segments.length < 2) return;

    final firstSeg = _segments.first;
    final lastSeg = _segments.last;
    final halfRoad = GameConstants.roadWidth / 2;
    final extend = 20.0;

    for (final side in [-1.0, 1.0]) {
      final baseX = side * halfRoad;

      final p1 = camera.project(Vec3(baseX + side * 0.1, -0.1, firstSeg.z), screenSize);
      final p2 = camera.project(Vec3(baseX + side * extend, -0.1, firstSeg.z), screenSize);
      final p3 = camera.project(Vec3(baseX + side * extend, -0.1, lastSeg.z), screenSize);
      final p4 = camera.project(Vec3(baseX + side * 0.1, -0.1, lastSeg.z), screenSize);

      if (p1 == null || p2 == null || p3 == null || p4 == null) continue;

      final groundPath = Path()
        ..moveTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..lineTo(p3.dx, p3.dy)
        ..lineTo(p4.dx, p4.dy)
        ..close();

      final groundPaint = Paint()..color = GameConstants.grassColor;
      canvas.drawPath(groundPath, groundPaint);
    }
  }
}
