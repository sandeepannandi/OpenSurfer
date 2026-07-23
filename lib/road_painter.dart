import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'scene_projection.dart';

class RoadPainter extends CustomPainter {
  final double cameraAbsoluteZ;
  final SceneProjection proj;
  final double segmentLength;
  final double maxZ;

  RoadPainter({
    required this.cameraAbsoluteZ,
    required this.proj,
    required this.segmentLength,
    required this.maxZ,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // ─── BRIGHT SUNNY SKY ───
    final skyRect = Rect.fromLTRB(0, 0, size.width, proj.horizonY);
    final skyPaint = Paint()..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF1A73E8), // deep vivid blue
        const Color(0xFF42A5F5), // bright blue
        const Color(0xFF64B5F6), // light blue
        const Color(0xFF90CAF9), // soft sky
        const Color(0xFFBBDEFB), // pale horizon
      ],
      stops: const [0.0, 0.2, 0.45, 0.7, 1.0],
    ).createShader(skyRect);
    canvas.drawRect(skyRect, skyPaint);

    // ─── SUN ☀️ ───
    double sunX = size.width * 0.7;
    double sunY = proj.horizonY * 0.25;
    double sunRadius = math.min(size.width, size.height) * 0.045;

    // Sun glow (outer)
    final sunGlowPaint = Paint()
      ..color = const Color(0xFFFFF176).withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30);
    canvas.drawCircle(Offset(sunX, sunY), sunRadius * 3, sunGlowPaint);

    // Sun glow (inner)
    final sunGlow2 = Paint()
      ..color = const Color(0xFFFFEE58).withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
    canvas.drawCircle(Offset(sunX, sunY), sunRadius * 1.8, sunGlow2);

    // Sun rays
    final rayPaint = Paint()
      ..color = const Color(0xFFFFF9C4).withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;
    for (int i = 0; i < 12; i++) {
      double angle = i * (2 * math.pi / 12);
      double rayX1 = sunX + math.cos(angle) * sunRadius * 1.1;
      double rayY1 = sunY + math.sin(angle) * sunRadius * 1.1;
      double rayX2 = sunX + math.cos(angle) * sunRadius * 2.2;
      double rayY2 = sunY + math.sin(angle) * sunRadius * 2.2;
      double rayX3 = sunX + math.cos(angle + 0.15) * sunRadius * 2.0;
      double rayY3 = sunY + math.sin(angle + 0.15) * sunRadius * 2.0;
      double rayX4 = sunX + math.cos(angle + 0.15) * sunRadius * 1.2;
      double rayY4 = sunY + math.sin(angle + 0.15) * sunRadius * 1.2;
      final rayPath = Path()
        ..moveTo(rayX1, rayY1)
        ..lineTo(rayX2, rayY2)
        ..lineTo(rayX3, rayY3)
        ..lineTo(rayX4, rayY4)
        ..close();
      canvas.drawPath(rayPath, rayPaint);
    }

    // Sun body
    final sunBodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.0, 0.0),
        radius: 1.0,
        colors: const [
          Color(0xFFFFFDE7), // white center
          Color(0xFFFFF176), // light yellow
          Color(0xFFFFCA28), // amber edge
        ],
      ).createShader(Rect.fromCircle(center: Offset(sunX, sunY), radius: sunRadius));
    canvas.drawCircle(Offset(sunX, sunY), sunRadius, sunBodyPaint);

    // Sun bright center
    canvas.drawCircle(
      Offset(sunX, sunY), sunRadius * 0.5,
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );

    // ─── CLOUDS ☁️ ───
    void drawCloud(double cx, double cy, double scale, double alpha) {
      final cloudPaint = Paint()
        ..color = Colors.white.withValues(alpha: alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6.0 * scale);
      
      // Cloud is made of overlapping circles
      final offsets = [
        Offset(0, 0),
        Offset(-35 * scale, -8 * scale),
        Offset(35 * scale, -5 * scale),
        Offset(-20 * scale, -15 * scale),
        Offset(25 * scale, -12 * scale),
        Offset(-10 * scale, -18 * scale),
        Offset(10 * scale, -16 * scale),
        Offset(45 * scale, 0),
        Offset(-45 * scale, 0),
      ];
      final radii = [
        22 * scale, 18 * scale, 18 * scale, 15 * scale, 15 * scale,
        12 * scale, 12 * scale, 14 * scale, 14 * scale,
      ];
      for (int i = 0; i < offsets.length; i++) {
        canvas.drawCircle(
          Offset(cx + offsets[i].dx, cy + offsets[i].dy),
          radii[i],
          cloudPaint,
        );
      }
    }

    drawCloud(size.width * 0.2, proj.horizonY * 0.35, 1.2, 0.85);
    drawCloud(size.width * 0.5, proj.horizonY * 0.18, 1.5, 0.7);
    drawCloud(size.width * 0.15, proj.horizonY * 0.55, 0.9, 0.6);
    drawCloud(size.width * 0.35, proj.horizonY * 0.45, 0.8, 0.55);
    drawCloud(size.width * 0.75, proj.horizonY * 0.30, 1.0, 0.75);
    drawCloud(size.width * 0.88, proj.horizonY * 0.50, 0.7, 0.5);
    drawCloud(size.width * 0.6, proj.horizonY * 0.55, 0.6, 0.45);

    // ─── DISTANT GREEN HILLS ───
    final hillPaint = Paint()
      ..color = const Color(0xFF2E7D32)
      ..style = PaintingStyle.fill;
    final hillPath = Path();
    hillPath.moveTo(0, proj.horizonY);
    for (double x = 0; x <= size.width; x += 15) {
      double t = x / size.width;
      double noise = math.sin(t * 10) * 20 + math.sin(t * 22) * 10 + math.sin(t * 38) * 5;
      hillPath.lineTo(x, proj.horizonY - 30 - noise.abs());
    }
    hillPath.lineTo(size.width, proj.horizonY);
    hillPath.close();
    canvas.drawPath(hillPath, hillPaint);

    // Secondary hills (further back, lighter)
    final hillPaint2 = Paint()
      ..color = const Color(0xFF43A047).withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;
    final hillPath2 = Path();
    hillPath2.moveTo(0, proj.horizonY);
    for (double x = 0; x <= size.width; x += 15) {
      double t = x / size.width;
      double noise = math.sin(t * 8 + 2) * 25 + math.sin(t * 18 + 1) * 12;
      hillPath2.lineTo(x, proj.horizonY - 45 - noise.abs());
    }
    hillPath2.lineTo(size.width, proj.horizonY);
    hillPath2.close();
    canvas.drawPath(hillPath2, hillPaint2);

    // ─── GROUND (Bright Grass) ───
    // Draw a gradient for depth on the ground
    final groundRect = Rect.fromLTRB(0, proj.horizonY, size.width, size.height);
    final groundPaint = Paint()..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: const [
        Color(0xFF388E3C), // lighter at horizon
        Color(0xFF2E7D32), // mid
        Color(0xFF1B5E20), // darker near camera
      ],
      stops: const [0.0, 0.5, 1.0],
    ).createShader(groundRect);
    canvas.drawRect(groundRect, groundPaint);

    // ─── DRAW ROAD SEGMENTS ───
    double zOffset = cameraAbsoluteZ % segmentLength;
    int totalSegments = (maxZ / segmentLength).ceil();

    for (int i = totalSegments; i >= 0; i--) {
      double segZStart = (i * segmentLength) - zOffset;
      double segZEnd = segZStart + segmentLength;

      if (segZStart < 0.01) segZStart = 0.01;
      if (segZEnd < 0.01) continue;

      bool isDark = (i + (cameraAbsoluteZ ~/ segmentLength)) % 2 == 0;

      // Even bigger road dimensions for larger scale
      double roadWidth = 4.5;
      double rumbleWidth = 5.0;
      double shoulderWidth = 6.0;

      Color roadColor = isDark ? const Color(0xFF4A4A4A) : const Color(0xFF606060);
      Color grassColor = isDark ? const Color(0xFF1E3D1A) : const Color(0xFF2D5A27);
      Color rumbleColor = isDark ? const Color(0xFFCC0000) : Colors.white;
      Color shoulderColor = isDark ? const Color(0xFF6B4226) : const Color(0xFF8B5E3C);

      // Project road boundaries
      ProjectedPoint p1_road = proj.project(-roadWidth, 0, segZEnd);
      ProjectedPoint p2_road = proj.project(roadWidth, 0, segZEnd);
      ProjectedPoint p3_road = proj.project(roadWidth, 0, segZStart);
      ProjectedPoint p4_road = proj.project(-roadWidth, 0, segZStart);

      ProjectedPoint p1_rumble = proj.project(-rumbleWidth, 0, segZEnd);
      ProjectedPoint p2_rumble = proj.project(rumbleWidth, 0, segZEnd);
      ProjectedPoint p3_rumble = proj.project(rumbleWidth, 0, segZStart);
      ProjectedPoint p4_rumble = proj.project(-rumbleWidth, 0, segZStart);

      ProjectedPoint p1_shoulder = proj.project(-shoulderWidth, 0, segZEnd);
      ProjectedPoint p2_shoulder = proj.project(shoulderWidth, 0, segZEnd);
      ProjectedPoint p3_shoulder = proj.project(shoulderWidth, 0, segZStart);
      ProjectedPoint p4_shoulder = proj.project(-shoulderWidth, 0, segZStart);

      // Draw Grass (fills left and right of shoulder)
      Path grassLeft = Path()
        ..moveTo(0, p1_shoulder.y)
        ..lineTo(p1_shoulder.x, p1_shoulder.y)
        ..lineTo(p4_shoulder.x, p4_shoulder.y)
        ..lineTo(0, p4_shoulder.y)
        ..close();
      canvas.drawPath(grassLeft, Paint()..color = grassColor);

      Path grassRight = Path()
        ..moveTo(size.width, p2_shoulder.y)
        ..lineTo(p2_shoulder.x, p2_shoulder.y)
        ..lineTo(p3_shoulder.x, p3_shoulder.y)
        ..lineTo(size.width, p3_shoulder.y)
        ..close();
      canvas.drawPath(grassRight, Paint()..color = grassColor);

      // Draw Shoulders (dirt)
      Path shoulderLeft = Path()
        ..moveTo(p1_shoulder.x, p1_shoulder.y)
        ..lineTo(p1_rumble.x, p1_rumble.y)
        ..lineTo(p4_rumble.x, p4_rumble.y)
        ..lineTo(p4_shoulder.x, p4_shoulder.y)
        ..close();
      canvas.drawPath(shoulderLeft, Paint()..color = shoulderColor);

      Path shoulderRight = Path()
        ..moveTo(p2_rumble.x, p2_rumble.y)
        ..lineTo(p2_shoulder.x, p2_shoulder.y)
        ..lineTo(p3_shoulder.x, p3_shoulder.y)
        ..lineTo(p3_rumble.x, p3_rumble.y)
        ..close();
      canvas.drawPath(shoulderRight, Paint()..color = shoulderColor);

      // Draw Rumble Strips
      Path rumblePath = Path()
        ..moveTo(p1_rumble.x, p1_rumble.y)
        ..lineTo(p2_rumble.x, p2_rumble.y)
        ..lineTo(p3_rumble.x, p3_rumble.y)
        ..lineTo(p4_rumble.x, p4_rumble.y)
        ..close();
      canvas.drawPath(rumblePath, Paint()..color = rumbleColor);

      // Draw Road with subtle gradient
      final roadRect = Path()
        ..moveTo(p1_road.x, p1_road.y)
        ..lineTo(p2_road.x, p2_road.y)
        ..lineTo(p3_road.x, p3_road.y)
        ..lineTo(p4_road.x, p4_road.y)
        ..close();
      
      final roadPaint = Paint()..color = roadColor;
      canvas.drawPath(roadRect, roadPaint);

      // Draw Lane Markings (dashed center line)
      if (segZStart > 1.0 && (i % 3 == 0 || i % 3 == 1)) {
        ProjectedPoint laneLeft = proj.project(-0.2, 0, segZEnd);
        ProjectedPoint laneRight = proj.project(0.2, 0, segZEnd);
        ProjectedPoint laneLeft2 = proj.project(-0.2, 0, segZStart);
        ProjectedPoint laneRight2 = proj.project(0.2, 0, segZStart);

        Path lanePath = Path()
          ..moveTo(laneLeft.x, laneLeft.y)
          ..lineTo(laneRight.x, laneRight.y)
          ..lineTo(laneRight2.x, laneRight2.y)
          ..lineTo(laneLeft2.x, laneLeft2.y)
          ..close();
        canvas.drawPath(lanePath, Paint()..color = Colors.yellow[600]!);
      }

      // Draw Road Edge Lines (white lines on both sides)
      if (segZStart > 0.5) {
        double edgeOffset = roadWidth - 0.25;
        ProjectedPoint edgeL1 = proj.project(-edgeOffset, 0, segZEnd);
        ProjectedPoint edgeL2 = proj.project(-edgeOffset, 0, segZStart);
        ProjectedPoint edgeR1 = proj.project(edgeOffset, 0, segZEnd);
        ProjectedPoint edgeR2 = proj.project(edgeOffset, 0, segZStart);

        canvas.drawLine(
          Offset(edgeL1.x, edgeL1.y),
          Offset(edgeL2.x, edgeL2.y),
          Paint()..color = Colors.white..strokeWidth = 3.0,
        );
        canvas.drawLine(
          Offset(edgeR1.x, edgeR1.y),
          Offset(edgeR2.x, edgeR2.y),
          Paint()..color = Colors.white..strokeWidth = 3.0,
        );
      }
    }

    // ─── Warm haze effect near horizon (sunny glow) ───
    final hazeRect = Rect.fromLTRB(0, proj.horizonY - 20, size.width, proj.horizonY + 120);
    final hazePaint = Paint()..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFFFFF9C4).withValues(alpha: 0.3),
        Colors.transparent,
      ],
    ).createShader(hazeRect);
    canvas.drawRect(hazeRect, hazePaint);
  }

  @override
  bool shouldRepaint(covariant RoadPainter oldDelegate) {
    return oldDelegate.cameraAbsoluteZ != cameraAbsoluteZ;
  }
}
