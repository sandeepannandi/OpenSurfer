import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'scene_projection.dart';

class RoadPainter extends CustomPainter {
  final double cameraAbsoluteZ;
  final SceneProjection proj;
  final double segmentLength;
  final double maxZ;
  final double laneSpacing;

  RoadPainter({
    required this.cameraAbsoluteZ,
    required this.proj,
    required this.segmentLength,
    required this.maxZ,
    required this.laneSpacing,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // ─── BRIGHT SUNNY SKY ───
    final skyRect = Rect.fromLTRB(0, 0, size.width, proj.horizonY);
    final skyPaint = Paint()..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF1565C0), // deep vivid blue
        const Color(0xFF42A5F5), // bright blue
        const Color(0xFF64B5F6), // light blue
        const Color(0xFF90CAF9), // soft sky
        const Color(0xFFBBDEFB), // pale horizon
      ],
      stops: const [0.0, 0.2, 0.45, 0.7, 1.0],
    ).createShader(skyRect);
    canvas.drawRect(skyRect, skyPaint);

    // ─── SUN ☀️ ───
    double sunX = size.width * 0.72;
    double sunY = proj.horizonY * 0.22;
    double sunRadius = math.min(size.width, size.height) * 0.048;

    // Sun glow (outer) — big soft halo
    final sunGlowPaint = Paint()
      ..color = const Color(0xFFFFF176).withOpacity(0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);
    canvas.drawCircle(Offset(sunX, sunY), sunRadius * 4, sunGlowPaint);

    // Sun glow (inner)
    final sunGlow2 = Paint()
      ..color = const Color(0xFFFFEE58).withOpacity(0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawCircle(Offset(sunX, sunY), sunRadius * 2.2, sunGlow2);

    // Sun rays (longer, more prominent)
    final rayPaint = Paint()
      ..color = const Color(0xFFFFF9C4).withOpacity(0.25)
      ..style = PaintingStyle.fill;
    for (int i = 0; i < 12; i++) {
      double angle = i * (2 * math.pi / 12);
      double rayX1 = sunX + math.cos(angle) * sunRadius * 1.1;
      double rayY1 = sunY + math.sin(angle) * sunRadius * 1.1;
      double rayX2 = sunX + math.cos(angle) * sunRadius * 2.8;
      double rayY2 = sunY + math.sin(angle) * sunRadius * 2.8;
      double rayX3 = sunX + math.cos(angle + 0.12) * sunRadius * 2.5;
      double rayY3 = sunY + math.sin(angle + 0.12) * sunRadius * 2.5;
      double rayX4 = sunX + math.cos(angle + 0.12) * sunRadius * 1.2;
      double rayY4 = sunY + math.sin(angle + 0.12) * sunRadius * 1.2;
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
      Paint()..color = Colors.white.withOpacity(0.6),
    );

    // ─── CLOUDS ☁️ ───
    void drawCloud(double cx, double cy, double scale, double alpha) {
      final cloudPaint = Paint()
        ..color = Colors.white.withOpacity(alpha * 0.85)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 8.0 * scale);
      
      // Cloud is made of overlapping circles — bigger fluffier clouds
      final offsets = [
        Offset(0, 0),
        Offset(-40 * scale, -10 * scale),
        Offset(40 * scale, -6 * scale),
        Offset(-22 * scale, -18 * scale),
        Offset(28 * scale, -14 * scale),
        Offset(-12 * scale, -22 * scale),
        Offset(12 * scale, -20 * scale),
        Offset(50 * scale, 0),
        Offset(-50 * scale, 0),
      ];
      final radii = [
        26 * scale, 20 * scale, 20 * scale, 16 * scale, 16 * scale,
        14 * scale, 14 * scale, 16 * scale, 16 * scale,
      ];
      for (int i = 0; i < offsets.length; i++) {
        canvas.drawCircle(
          Offset(cx + offsets[i].dx, cy + offsets[i].dy),
          radii[i],
          cloudPaint,
        );
      }
    }

    drawCloud(size.width * 0.2, proj.horizonY * 0.32, 1.4, 0.9);
    drawCloud(size.width * 0.5, proj.horizonY * 0.16, 1.6, 0.75);
    drawCloud(size.width * 0.12, proj.horizonY * 0.52, 1.0, 0.65);
    drawCloud(size.width * 0.35, proj.horizonY * 0.42, 0.9, 0.6);
    drawCloud(size.width * 0.78, proj.horizonY * 0.28, 1.2, 0.8);
    drawCloud(size.width * 0.88, proj.horizonY * 0.48, 0.8, 0.55);
    drawCloud(size.width * 0.6, proj.horizonY * 0.52, 0.7, 0.5);
    drawCloud(size.width * 0.92, proj.horizonY * 0.20, 1.1, 0.7);

    // ─── DISTANT GREEN HILLS ───
    final hillPaint = Paint()
      ..color = const Color(0xFF2E7D32)
      ..style = PaintingStyle.fill;
    final hillPath = Path();
    hillPath.moveTo(0, proj.horizonY);
    for (double x = 0; x <= size.width; x += 15) {
      double t = x / size.width;
      double noise = math.sin(t * 10) * 20 + math.sin(t * 22) * 10 + math.sin(t * 38) * 5;
      hillPath.lineTo(x, proj.horizonY - 35 - noise.abs());
    }
    hillPath.lineTo(size.width, proj.horizonY);
    hillPath.close();
    canvas.drawPath(hillPath, hillPaint);

    // Secondary hills (further back, lighter)
    final hillPaint2 = Paint()
      ..color = const Color(0xFF43A047).withOpacity(0.5)
      ..style = PaintingStyle.fill;
    final hillPath2 = Path();
    hillPath2.moveTo(0, proj.horizonY);
    for (double x = 0; x <= size.width; x += 15) {
      double t = x / size.width;
      double noise = math.sin(t * 8 + 2) * 25 + math.sin(t * 18 + 1) * 12;
      hillPath2.lineTo(x, proj.horizonY - 50 - noise.abs());
    }
    hillPath2.lineTo(size.width, proj.horizonY);
    hillPath2.close();
    canvas.drawPath(hillPath2, hillPaint2);

    // ─── GROUND (Bright Grass) ───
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

    // ─── DRAW ROAD SEGMENTS (Single Color) ───
    double zOffset = cameraAbsoluteZ % segmentLength;
    int totalSegments = (maxZ / segmentLength).ceil();

    // Road is a single dark gray color
    const Color roadColor = Color(0xFF505050);
    const Color grassColor = Color(0xFF2D5A27);
    const Color rumbleColor = Colors.white;
    const Color shoulderColor = Color(0xFF8B5E3C);

    for (int i = totalSegments; i >= 0; i--) {
      double segZStart = (i * segmentLength) - zOffset;
      double segZEnd = segZStart + segmentLength;

      if (segZStart < 0.01) segZStart = 0.01;
      if (segZEnd < 0.01) continue;

      // Road dimensions relative to laneSpacing for 3 equal width lanes
      double roadWidth = laneSpacing * 2.0;
      double rumbleWidth = roadWidth + 0.15;
      double shoulderWidth = roadWidth + 0.45;

      // Project road boundaries
      ProjectedPoint p1Road = proj.project(-roadWidth, 0, segZEnd);
      ProjectedPoint p2Road = proj.project(roadWidth, 0, segZEnd);
      ProjectedPoint p3Road = proj.project(roadWidth, 0, segZStart);
      ProjectedPoint p4Road = proj.project(-roadWidth, 0, segZStart);

      ProjectedPoint p1Rumble = proj.project(-rumbleWidth, 0, segZEnd);
      ProjectedPoint p2Rumble = proj.project(rumbleWidth, 0, segZEnd);
      ProjectedPoint p3Rumble = proj.project(rumbleWidth, 0, segZStart);
      ProjectedPoint p4Rumble = proj.project(-rumbleWidth, 0, segZStart);

      ProjectedPoint p1Shoulder = proj.project(-shoulderWidth, 0, segZEnd);
      ProjectedPoint p2Shoulder = proj.project(shoulderWidth, 0, segZEnd);
      ProjectedPoint p3Shoulder = proj.project(shoulderWidth, 0, segZStart);
      ProjectedPoint p4Shoulder = proj.project(-shoulderWidth, 0, segZStart);

      // Draw Grass (fills left and right of shoulder)
      Path grassLeft = Path()
        ..moveTo(0, p1Shoulder.y)
        ..lineTo(p1Shoulder.x, p1Shoulder.y)
        ..lineTo(p4Shoulder.x, p4Shoulder.y)
        ..lineTo(0, p4Shoulder.y)
        ..close();
      canvas.drawPath(grassLeft, Paint()..color = grassColor);

      Path grassRight = Path()
        ..moveTo(size.width, p2Shoulder.y)
        ..lineTo(p2Shoulder.x, p2Shoulder.y)
        ..lineTo(p3Shoulder.x, p3Shoulder.y)
        ..lineTo(size.width, p3Shoulder.y)
        ..close();
      canvas.drawPath(grassRight, Paint()..color = grassColor);

      // Draw Shoulders (dirt)
      Path shoulderLeft = Path()
        ..moveTo(p1Shoulder.x, p1Shoulder.y)
        ..lineTo(p1Rumble.x, p1Rumble.y)
        ..lineTo(p4Rumble.x, p4Rumble.y)
        ..lineTo(p4Shoulder.x, p4Shoulder.y)
        ..close();
      canvas.drawPath(shoulderLeft, Paint()..color = shoulderColor);

      Path shoulderRight = Path()
        ..moveTo(p2Rumble.x, p2Rumble.y)
        ..lineTo(p2Shoulder.x, p2Shoulder.y)
        ..lineTo(p3Shoulder.x, p3Shoulder.y)
        ..lineTo(p3Rumble.x, p3Rumble.y)
        ..close();
      canvas.drawPath(shoulderRight, Paint()..color = shoulderColor);

      // Draw Rumble Strips (white)
      Path rumblePath = Path()
        ..moveTo(p1Rumble.x, p1Rumble.y)
        ..lineTo(p2Rumble.x, p2Rumble.y)
        ..lineTo(p3Rumble.x, p3Rumble.y)
        ..lineTo(p4Rumble.x, p4Rumble.y)
        ..close();
      canvas.drawPath(rumblePath, Paint()..color = rumbleColor);

      // Draw Road
      final roadRect = Path()
        ..moveTo(p1Road.x, p1Road.y)
        ..lineTo(p2Road.x, p2Road.y)
        ..lineTo(p3Road.x, p3Road.y)
        ..lineTo(p4Road.x, p4Road.y)
        ..close();
      
      canvas.drawPath(roadRect, Paint()..color = roadColor);

      // Draw 2 dashed white lines at equal distances (dividing road into 3 lanes)
      if (segZStart > 1.0 && (i % 3 == 0 || i % 3 == 1)) {
        final double lineWidth = 0.08;
        
        // Left line centered at -laneSpacing / 2
        double x1 = -laneSpacing / 2;
        ProjectedPoint l1L = proj.project(x1 - lineWidth / 2, 0, segZEnd);
        ProjectedPoint l1R = proj.project(x1 + lineWidth / 2, 0, segZEnd);
        ProjectedPoint l1L2 = proj.project(x1 - lineWidth / 2, 0, segZStart);
        ProjectedPoint l1R2 = proj.project(x1 + lineWidth / 2, 0, segZStart);

        Path path1 = Path()
          ..moveTo(l1L.x, l1L.y)
          ..lineTo(l1R.x, l1R.y)
          ..lineTo(l1R2.x, l1R2.y)
          ..lineTo(l1L2.x, l1L2.y)
          ..close();
        canvas.drawPath(path1, Paint()..color = Colors.white.withOpacity(0.75));

        // Right line centered at laneSpacing / 2
        double x2 = laneSpacing / 2;
        ProjectedPoint l2L = proj.project(x2 - lineWidth / 2, 0, segZEnd);
        ProjectedPoint l2R = proj.project(x2 + lineWidth / 2, 0, segZEnd);
        ProjectedPoint l2L2 = proj.project(x2 - lineWidth / 2, 0, segZStart);
        ProjectedPoint l2R2 = proj.project(x2 + lineWidth / 2, 0, segZStart);

        Path path2 = Path()
          ..moveTo(l2L.x, l2L.y)
          ..lineTo(l2R.x, l2R.y)
          ..lineTo(l2R2.x, l2R2.y)
          ..lineTo(l2L2.x, l2L2.y)
          ..close();
        canvas.drawPath(path2, Paint()..color = Colors.white.withOpacity(0.75));
      }

      // Draw Road Edge Lines (white lines on both sides)
      if (segZStart > 0.5) {
        double edgeOffset = roadWidth - 0.2;
        ProjectedPoint edgeL1 = proj.project(-edgeOffset, 0, segZEnd);
        ProjectedPoint edgeL2 = proj.project(-edgeOffset, 0, segZStart);
        ProjectedPoint edgeR1 = proj.project(edgeOffset, 0, segZEnd);
        ProjectedPoint edgeR2 = proj.project(edgeOffset, 0, segZStart);

        canvas.drawLine(
          Offset(edgeL1.x, edgeL1.y),
          Offset(edgeL2.x, edgeL2.y),
          Paint()..color = Colors.white.withOpacity(0.9)..strokeWidth = 2.5,
        );
        canvas.drawLine(
          Offset(edgeR1.x, edgeR1.y),
          Offset(edgeR2.x, edgeR2.y),
          Paint()..color = Colors.white.withOpacity(0.9)..strokeWidth = 2.5,
        );
      }
    }

    // ─── Warm haze effect near horizon (sunny glow) ───
    final hazeRect = Rect.fromLTRB(0, proj.horizonY - 20, size.width, proj.horizonY + 120);
    final hazePaint = Paint()..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFFFFF9C4).withOpacity(0.35),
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
