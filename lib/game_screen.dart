import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'scene_projection.dart';
import 'game_object.dart';
import 'road_painter.dart';

// ─────────────────────────────────────────────────────────
// 3D Sports Car Painter — detailed yellow supercar with
// curved body, wheel arches, dual exhaust, grille, and
// realistic 3D shading from a top-down perspective view.
// ─────────────────────────────────────────────────────────
class _CarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Curved body shape helpers — sports car silhouette
    // Car is viewed from above/rear: front (top, narrow) -> rear (bottom, wide)
    
    // Body width at different vertical positions (t = 0..1, top to bottom)
    double bodyWidth(double t) => (0.08 + 0.14 * t) * w;
    double bodyLeft(double t) => w / 2 - bodyWidth(t);
    double bodyRight(double t) => w / 2 + bodyWidth(t);

    // ── 0. Car Shadow ──
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    final shadowPath = Path()
      ..moveTo(bodyLeft(1.0) - w * 0.04, h * 0.94)
      ..quadraticBezierTo(w * 0.5 - w * 0.5, h * 1.06, bodyRight(1.0) + w * 0.04, h * 0.94)
      ..quadraticBezierTo(w * 0.5, h * 0.80, bodyLeft(1.0) - w * 0.04, h * 0.94)
      ..close();
    canvas.drawPath(shadowPath, shadowPaint);

    // ── 1. Main Body (curved supercar shape) ──
    final bodyPath = Path();
    // Top-left (front left nose)
    bodyPath.moveTo(bodyLeft(0.0) + w * 0.01, h * 0.01);
    // Top-right (front right nose)
    bodyPath.lineTo(bodyRight(0.0) - w * 0.01, h * 0.01);
    // Right side — bezier curve for wheel arch bulge
    bodyPath.lineTo(bodyRight(0.1), h * 0.08);
    bodyPath.quadraticBezierTo(bodyRight(0.0) + w * 0.06, h * 0.18, bodyRight(0.15) + w * 0.02, h * 0.22);
    // Right door area
    bodyPath.lineTo(bodyRight(0.38), h * 0.38);
    // Right rear wheel arch
    bodyPath.quadraticBezierTo(bodyRight(0.0) + w * 0.08, h * 0.60, bodyRight(0.55) + w * 0.02, h * 0.65);
    // Right rear quarter
    bodyPath.lineTo(bodyRight(0.75), h * 0.78);
    // Bottom-right (rear right)
    bodyPath.lineTo(bodyRight(1.0), h * 0.97);
    // Bottom edge with slight curve
    bodyPath.quadraticBezierTo(w / 2, h * 1.01, bodyLeft(1.0), h * 0.97);
    // Left side
    bodyPath.lineTo(bodyLeft(0.75), h * 0.78);
    bodyPath.lineTo(bodyLeft(0.55) - w * 0.02, h * 0.65);
    // Left rear wheel arch
    bodyPath.quadraticBezierTo(bodyLeft(0.0) + w * 0.08, h * 0.60, bodyLeft(0.38) - w * 0.02, h * 0.38);
    // Left door area
    bodyPath.lineTo(bodyLeft(0.15) - w * 0.02, h * 0.22);
    // Left front wheel arch
    bodyPath.quadraticBezierTo(bodyLeft(0.0) - w * 0.06, h * 0.18, bodyLeft(0.1), h * 0.08);
    bodyPath.close();

    // 3D body gradient — lighter on top (front facing the sun), darker at bottom
    final bodyShader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: const [
        Color(0xFFFFF59D), // bright yellow-white (front hood)
        Color(0xFFFFEE58), // sunny yellow
        Color(0xFFFFCA28), // warm yellow
        Color(0xFFFFB300), // amber
        Color(0xFFFF8F00), // deep amber (rear)
      ],
      stops: const [0.0, 0.15, 0.35, 0.6, 1.0],
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawPath(bodyPath, Paint()
      ..shader = bodyShader
      ..style = PaintingStyle.fill,
    );

    // Body outline
    canvas.drawPath(bodyPath, Paint()
      ..color = const Color(0xFFE65100).withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5,
    );

    // ── 2. Front Grille ──
    final grillePath = Path()
      ..moveTo(w / 2 - w * 0.04, h * 0.02)
      ..lineTo(w / 2 + w * 0.04, h * 0.02)
      ..lineTo(w / 2 + w * 0.05, h * 0.07)
      ..lineTo(w / 2 - w * 0.05, h * 0.07)
      ..close();
    canvas.drawPath(grillePath, Paint()..color = const Color(0xFF1A1A1A));
    
    // Grille horizontal bars
    for (int i = 0; i < 4; i++) {
      double gy = h * 0.03 + i * 0.01 * h;
      canvas.drawLine(
        Offset(w / 2 - w * 0.035, gy),
        Offset(w / 2 + w * 0.035, gy),
        Paint()..color = const Color(0xFF424242)..strokeWidth = 1.0,
      );
    }

    // ── 3. Hood Power Dome ──
    final hoodPath = Path()
      ..moveTo(bodyLeft(0.05), h * 0.05)
      ..lineTo(bodyRight(0.05), h * 0.05)
      ..quadraticBezierTo(w / 2, h * 0.08, bodyRight(0.18), h * 0.18)
      ..lineTo(bodyLeft(0.18), h * 0.18)
      ..quadraticBezierTo(w / 2, h * 0.15, bodyLeft(0.05), h * 0.05)
      ..close();
    canvas.drawPath(hoodPath, Paint()
      ..color = Colors.white.withValues(alpha: 0.15),
    );

    // Hood center line
    canvas.drawLine(
      Offset(w / 2, h * 0.07),
      Offset(w / 2, h * 0.17),
      Paint()
        ..color = const Color(0xFFE65100).withValues(alpha: 0.3)
        ..strokeWidth = 1.0,
    );

    // ── 4. Front Fender Vents ──
    final ventPaint = Paint()..color = const Color(0xFF1A1A1A).withValues(alpha: 0.6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(bodyLeft(0.08), h * 0.12, w * 0.04, h * 0.03),
        const Radius.circular(2),
      ),
      ventPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(bodyRight(0.08) - w * 0.04, h * 0.12, w * 0.04, h * 0.03),
        const Radius.circular(2),
      ),
      ventPaint,
    );

    // ── 5. Windshield (curved) ──
    final wsPath = Path()
      ..moveTo(bodyLeft(0.18) + w * 0.03, h * 0.18)
      ..quadraticBezierTo(bodyLeft(0.18) + w * 0.02, h * 0.16, bodyLeft(0.18) + w * 0.01, h * 0.18)
      ..lineTo(bodyRight(0.18) - w * 0.01, h * 0.18)
      ..quadraticBezierTo(bodyRight(0.18) - w * 0.02, h * 0.16, bodyRight(0.18) - w * 0.03, h * 0.18)
      ..lineTo(bodyRight(0.38) - w * 0.04, h * 0.36)
      ..lineTo(bodyLeft(0.38) + w * 0.04, h * 0.36)
      ..close();
    
    final wsPaint = Paint()..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: const [
        Color(0xFFB3E5FC),
        Color(0xFF4FC3F7),
        Color(0xFF0288D1),
      ],
    ).createShader(wsPath.getBounds());
    canvas.drawPath(wsPath, wsPaint);

    // Windshield border
    canvas.drawPath(wsPath, Paint()
      ..color = const Color(0xFF01579B).withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0,
    );

    // Windshield reflection streak
    final wsReflect = Path()
      ..moveTo(bodyLeft(0.20) + w * 0.06, h * 0.20)
      ..lineTo(bodyLeft(0.20) + w * 0.12, h * 0.20)
      ..lineTo(bodyLeft(0.36) + w * 0.10, h * 0.34)
      ..lineTo(bodyLeft(0.36) + w * 0.04, h * 0.34)
      ..close();
    canvas.drawPath(wsReflect, Paint()
      ..color = Colors.white.withValues(alpha: 0.35),
    );

    // ── 6. A-Pillars (windscreen frame) ──
    final pillarPaint = Paint()
      ..color = const Color(0xFF1A1A1A)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(bodyLeft(0.18) + w * 0.02, h * 0.19),
      Offset(bodyLeft(0.38) + w * 0.04, h * 0.36),
      Paint()
        ..color = const Color(0xFF1A1A1A)
        ..strokeWidth = 2.0,
    );
    canvas.drawLine(
      Offset(bodyRight(0.18) - w * 0.02, h * 0.19),
      Offset(bodyRight(0.38) - w * 0.04, h * 0.36),
      Paint()
        ..color = const Color(0xFF1A1A1A)
        ..strokeWidth = 2.0,
    );

    // ── 7. Roof (dark tinted) ──
    final roofPath = Path()
      ..moveTo(bodyLeft(0.38) + w * 0.04, h * 0.36)
      ..lineTo(bodyRight(0.38) - w * 0.04, h * 0.36)
      ..lineTo(bodyRight(0.52) - w * 0.04, h * 0.50)
      ..lineTo(bodyLeft(0.52) + w * 0.04, h * 0.50)
      ..close();
    canvas.drawPath(roofPath, Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [
          Color(0xFF424242),
          Color(0xFF212121),
          Color(0xFF1A1A1A),
        ],
      ).createShader(roofPath.getBounds()),
    );

    // Roof highlight (glass reflection)
    final roofHighlight = Path()
      ..moveTo(bodyLeft(0.40) + w * 0.06, h * 0.38)
      ..lineTo(bodyLeft(0.40) + w * 0.10, h * 0.38)
      ..lineTo(bodyLeft(0.50) + w * 0.08, h * 0.48)
      ..lineTo(bodyLeft(0.50) + w * 0.04, h * 0.48)
      ..close();
    canvas.drawPath(roofHighlight, Paint()
      ..color = Colors.white.withValues(alpha: 0.12),
    );

    // ── 8. Rear Window ──
    final rwPath = Path()
      ..moveTo(bodyLeft(0.52) + w * 0.04, h * 0.50)
      ..lineTo(bodyRight(0.52) - w * 0.04, h * 0.50)
      ..lineTo(bodyRight(0.65) - w * 0.03, h * 0.62)
      ..lineTo(bodyLeft(0.65) + w * 0.03, h * 0.62)
      ..close();
    canvas.drawPath(rwPath, Paint()
      ..color = const Color(0xFF29B6F6).withValues(alpha: 0.6),
    );
    canvas.drawPath(rwPath, Paint()
      ..color = const Color(0xFF01579B).withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0,
    );

    // ── 9. Decklid / Trunk ──
    final trunkPath = Path()
      ..moveTo(bodyLeft(0.65), h * 0.62)
      ..lineTo(bodyRight(0.65), h * 0.62)
      ..lineTo(bodyRight(0.78), h * 0.75)
      ..lineTo(bodyLeft(0.78), h * 0.75)
      ..close();
    canvas.drawPath(trunkPath, Paint()
      ..color = const Color(0xFFFFB300).withValues(alpha: 0.3),
    );

    // ── 10. Rear Diffuser ──
    final diffPath = Path()
      ..moveTo(bodyLeft(0.78) - w * 0.01, h * 0.75)
      ..lineTo(bodyRight(0.78) + w * 0.01, h * 0.75)
      ..lineTo(bodyRight(1.0) + w * 0.01, h * 0.95)
      ..lineTo(bodyLeft(1.0) - w * 0.01, h * 0.95)
      ..close();
    canvas.drawPath(diffPath, Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [
          Color(0xFF616161),
          Color(0xFF424242),
          Color(0xFF212121),
        ],
      ).createShader(diffPath.getBounds()),
    );

    // ── 11. Dual Exhaust ──
    final exhaustPaint = Paint()..color = const Color(0xFF9E9E9E);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2 - w * 0.04, h * 0.92), width: w * 0.025, height: h * 0.015),
      exhaustPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2 + w * 0.04, h * 0.92), width: w * 0.025, height: h * 0.015),
      exhaustPaint,
    );
    // Exhaust tips inner
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2 - w * 0.04, h * 0.92), width: w * 0.012, height: h * 0.008),
      Paint()..color = const Color(0xFF1A1A1A),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2 + w * 0.04, h * 0.92), width: w * 0.012, height: h * 0.008),
      Paint()..color = const Color(0xFF1A1A1A),
    );

    // ── 12. Headlights (front) — angular sports car lights ──
    final hlPaint = Paint()..color = const Color(0xFFFFF9C4);
    final hlGlow = Paint()
      ..color = const Color(0xFFFFF9C4).withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    
    // Left headlight (angular shape)
    final hlLeftPath = Path()
      ..moveTo(bodyLeft(0.01) + w * 0.02, h * 0.01)
      ..lineTo(bodyLeft(0.0) + w * 0.07, h * 0.01)
      ..lineTo(bodyLeft(0.0) + w * 0.06, h * 0.05)
      ..lineTo(bodyLeft(0.01) + w * 0.02, h * 0.04)
      ..close();
    canvas.drawPath(hlLeftPath, Paint()..shader = RadialGradient(
      center: const Alignment(0.5, 0.5),
      radius: 1.0,
      colors: const [Colors.white, Color(0xFFFFF9C4), Color(0xFFFFEE58)],
    ).createShader(hlLeftPath.getBounds()));
    canvas.drawPath(hlLeftPath, Paint()..color = Colors.white.withValues(alpha: 0.3)..style = PaintingStyle.stroke..strokeWidth = 1.0);

    // Right headlight
    final hlRightPath = Path()
      ..moveTo(bodyRight(0.01) - w * 0.02, h * 0.01)
      ..lineTo(bodyRight(0.0) - w * 0.07, h * 0.01)
      ..lineTo(bodyRight(0.0) - w * 0.06, h * 0.05)
      ..lineTo(bodyRight(0.01) - w * 0.02, h * 0.04)
      ..close();
    canvas.drawPath(hlRightPath, Paint()..shader = RadialGradient(
      center: const Alignment(0.5, 0.5),
      radius: 1.0,
      colors: const [Colors.white, Color(0xFFFFF9C4), Color(0xFFFFEE58)],
    ).createShader(hlRightPath.getBounds()));
    canvas.drawPath(hlRightPath, Paint()..color = Colors.white.withValues(alpha: 0.3)..style = PaintingStyle.stroke..strokeWidth = 1.0);

    // Headlight glow on road
    canvas.drawCircle(Offset(w / 2 - w * 0.15, h * 0.01), w * 0.04, hlGlow);
    canvas.drawCircle(Offset(w / 2 + w * 0.15, h * 0.01), w * 0.04, hlGlow);

    // ── 13. Taillights (rear) — sleek LED strips ──
    final tlPaint = Paint()..color = const Color(0xFFFF1744);
    
    // Left taillight
    final tlLeftPath = Path()
      ..moveTo(bodyLeft(0.78), h * 0.78)
      ..lineTo(bodyLeft(0.90), h * 0.88)
      ..lineTo(bodyLeft(1.0), h * 0.96)
      ..lineTo(bodyLeft(0.95), h * 0.96)
      ..lineTo(bodyLeft(0.78) - w * 0.01, h * 0.82)
      ..close();
    canvas.drawPath(tlLeftPath, tlPaint);
    
    // Right taillight
    final tlRightPath = Path()
      ..moveTo(bodyRight(0.78), h * 0.78)
      ..lineTo(bodyRight(0.90), h * 0.88)
      ..lineTo(bodyRight(1.0), h * 0.96)
      ..lineTo(bodyRight(0.95), h * 0.96)
      ..lineTo(bodyRight(0.78) + w * 0.01, h * 0.82)
      ..close();
    canvas.drawPath(tlRightPath, tlPaint);

    // Taillight glow
    final tlGlow = Paint()
      ..color = const Color(0xFFFF1744).withValues(alpha: 0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawPath(tlLeftPath, tlGlow);
    canvas.drawPath(tlRightPath, tlGlow);

    // Center brake light (third brake light)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w / 2, h * 0.94), width: w * 0.06, height: h * 0.01),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFFF1744),
    );

    // ── 14. Wheels with Tire Tread ──
    void drawWheel(double cx, double cy, double radius) {
      // Tire shadow
      canvas.drawCircle(
        Offset(cx + 1, cy + 2),
        radius,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );

      // Tire
      canvas.drawCircle(
        Offset(cx, cy),
        radius,
        Paint()..color = const Color(0xFF1A1A1A),
      );
      // Tire tread pattern (small notches)
      final treadPaint = Paint()
        ..color = const Color(0xFF333333)
        ..strokeWidth = 1.0;
      for (int i = 0; i < 12; i++) {
        double angle = i * (2 * math.pi / 12);
        double innerR = radius * 0.85;
        double outerR = radius * 0.97;
        canvas.drawLine(
          Offset(cx + math.cos(angle) * innerR, cy + math.sin(angle) * innerR),
          Offset(cx + math.cos(angle) * outerR, cy + math.sin(angle) * outerR),
          treadPaint,
        );
      }
      // Tire sidewall highlight
      canvas.drawCircle(
        Offset(cx, cy),
        radius * 0.82,
        Paint()
          ..color = const Color(0xFF2C2C2C)
          ..style = PaintingStyle.fill,
      );
      // Alloy rim outer
      canvas.drawCircle(
        Offset(cx, cy),
        radius * 0.60,
        Paint()..color = const Color(0xFFBDBDBD),
      );
      // Alloy rim inner (darker)
      canvas.drawCircle(
        Offset(cx, cy),
        radius * 0.52,
        Paint()..color = const Color(0xFF757575),
      );
      // Rim center cap
      canvas.drawCircle(
        Offset(cx, cy),
        radius * 0.18,
        Paint()..color = const Color(0xFF424242),
      );
      // Spokes (sports car — 5 double spokes)
      for (int i = 0; i < 5; i++) {
        double angle = i * (2 * math.pi / 5);
        double innerR = radius * 0.22;
        double outerR = radius * 0.55;
        // Main spoke
        canvas.drawLine(
          Offset(cx + math.cos(angle) * innerR, cy + math.sin(angle) * innerR),
          Offset(cx + math.cos(angle) * outerR, cy + math.sin(angle) * outerR),
          Paint()
            ..color = const Color(0xFFE0E0E0)
            ..strokeWidth = 2.5
            ..strokeCap = StrokeCap.round,
        );
        // Secondary spoke (split spoke design)
        double splitAngle = angle + 0.15;
        canvas.drawLine(
          Offset(cx + math.cos(splitAngle) * innerR * 1.3, cy + math.sin(splitAngle) * innerR * 1.3),
          Offset(cx + math.cos(splitAngle) * outerR * 0.9, cy + math.sin(splitAngle) * outerR * 0.9),
          Paint()
            ..color = const Color(0xFFBDBDBD)
            ..strokeWidth = 1.5
            ..strokeCap = StrokeCap.round,
        );
      }
    }

    // Wheel positions — wider track for sports car look
    double frontY = h * 0.13;
    double rearY = h * 0.80;
    double frontRadius = w * 0.055;
    double rearRadius = w * 0.075;
    double trackWidth = w * 0.15;

    // Left front
    drawWheel(w / 2 - trackWidth, frontY, frontRadius);
    // Right front
    drawWheel(w / 2 + trackWidth, frontY, frontRadius);
    // Left rear
    drawWheel(w / 2 - trackWidth - w * 0.01, rearY, rearRadius);
    // Right rear
    drawWheel(w / 2 + trackWidth + w * 0.01, rearY, rearRadius);

    // ── 15. Side Skirts ──
    final skirtPaint = Paint()
      ..color = const Color(0xFF1A1A1A)
      ..style = PaintingStyle.fill;
    final skirtLeft = Path()
      ..moveTo(bodyLeft(0.18) - w * 0.01, h * 0.20)
      ..lineTo(bodyLeft(0.15) - w * 0.01, h * 0.20)
      ..lineTo(bodyLeft(0.38) - w * 0.01, h * 0.38)
      ..lineTo(bodyLeft(0.55) - w * 0.01, h * 0.52)
      ..lineTo(bodyLeft(0.52) - w * 0.01, h * 0.54)
      ..lineTo(bodyLeft(0.35) - w * 0.01, h * 0.40)
      ..close();
    canvas.drawPath(skirtLeft, skirtPaint);

    final skirtRight = Path()
      ..moveTo(bodyRight(0.18) + w * 0.01, h * 0.20)
      ..lineTo(bodyRight(0.15) + w * 0.01, h * 0.20)
      ..lineTo(bodyRight(0.38) + w * 0.01, h * 0.38)
      ..lineTo(bodyRight(0.55) + w * 0.01, h * 0.52)
      ..lineTo(bodyRight(0.52) + w * 0.01, h * 0.54)
      ..lineTo(bodyRight(0.35) + w * 0.01, h * 0.40)
      ..close();
    canvas.drawPath(skirtRight, skirtPaint);

    // ── 16. Side Mirrors ──
    final mirrorPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [Color(0xFF424242), Color(0xFF1A1A1A)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    // Left mirror
    canvas.drawOval(
      Rect.fromCenter(center: Offset(bodyLeft(0.25) - w * 0.03, h * 0.28), width: w * 0.06, height: h * 0.03),
      mirrorPaint,
    );
    // Mirror stem left
    canvas.drawLine(
      Offset(bodyLeft(0.25), h * 0.29),
      Offset(bodyLeft(0.25) - w * 0.03, h * 0.29),
      Paint()
        ..color = const Color(0xFF2C2C2C)
        ..strokeWidth = 1.5,
    );
    // Right mirror
    canvas.drawOval(
      Rect.fromCenter(center: Offset(bodyRight(0.25) + w * 0.03, h * 0.28), width: w * 0.06, height: h * 0.03),
      mirrorPaint,
    );
    // Mirror stem right
    canvas.drawLine(
      Offset(bodyRight(0.25), h * 0.29),
      Offset(bodyRight(0.25) + w * 0.03, h * 0.29),
      Paint()
        ..color = const Color(0xFF2C2C2C)
        ..strokeWidth = 1.5,
    );

    // ── 17. Body Highlights & Shine ──
    // Left side highlight
    final shineLeftPath = Path()
      ..moveTo(bodyLeft(0.10) + w * 0.01, h * 0.10)
      ..lineTo(bodyLeft(0.10) + w * 0.03, h * 0.10)
      ..lineTo(bodyLeft(0.35) + w * 0.02, h * 0.36)
      ..lineTo(bodyLeft(0.35) + w * 0.01, h * 0.36)
      ..close();
    canvas.drawPath(shineLeftPath, Paint()
      ..color = Colors.white.withValues(alpha: 0.15),
    );

    // Right side highlight
    final shineRightPath = Path()
      ..moveTo(bodyRight(0.10) - w * 0.01, h * 0.10)
      ..lineTo(bodyRight(0.10) - w * 0.03, h * 0.10)
      ..lineTo(bodyRight(0.35) - w * 0.02, h * 0.36)
      ..lineTo(bodyRight(0.35) - w * 0.01, h * 0.36)
      ..close();
    canvas.drawPath(shineRightPath, Paint()
      ..color = Colors.white.withValues(alpha: 0.15),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────
// ENHANCED TREE PAINTER
// ─────────────────────────────────────────────────────────
class _TreePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h * 0.92), width: w * 0.7, height: h * 0.08),
      shadowPaint,
    );

    // Trunk
    final trunkPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [Color(0xFF5D4037), Color(0xFF3E2723)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w / 2, h * 0.72), width: w * 0.18, height: h * 0.55),
        const Radius.circular(3),
      ),
      trunkPaint,
    );

    // Foliage — three overlapping circles
    final foliageColors = [
      const Color(0xFF1B5E20),
      const Color(0xFF2E7D32),
      const Color(0xFF388E3C),
      const Color(0xFF43A047),
    ];

    canvas.drawCircle(
      Offset(w * 0.3, h * 0.4), w * 0.35,
      Paint()..color = foliageColors[0],
    );
    canvas.drawCircle(
      Offset(w * 0.7, h * 0.4), w * 0.35,
      Paint()..color = foliageColors[1],
    );
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.25), w * 0.40,
      Paint()..color = foliageColors[2],
    );
    canvas.drawCircle(
      Offset(w * 0.45, h * 0.15), w * 0.30,
      Paint()..color = foliageColors[3],
    );

    // Foliage outline for depth
    final outlinePaint = Paint()
      ..color = const Color(0xFF1B5E20).withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(Offset(w * 0.3, h * 0.4), w * 0.35, outlinePaint);
    canvas.drawCircle(Offset(w * 0.7, h * 0.4), w * 0.35, outlinePaint);
    canvas.drawCircle(Offset(w * 0.5, h * 0.25), w * 0.40, outlinePaint);
    canvas.drawCircle(Offset(w * 0.45, h * 0.15), w * 0.30, outlinePaint);

    // Light highlight on top foliage
    canvas.drawCircle(
      Offset(w * 0.42, h * 0.12), w * 0.10,
      Paint()..color = const Color(0xFF66BB6A).withValues(alpha: 0.3),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────
// BUSH PAINTER
// ─────────────────────────────────────────────────────────
class _BushPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h * 0.85), width: w * 0.8, height: h * 0.1),
      shadowPaint,
    );

    // Bush body — rounded green shape
    final bushPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.0, -0.3),
        radius: 1.0,
        colors: const [
          Color(0xFF66BB6A),
          Color(0xFF388E3C),
          Color(0xFF1B5E20),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h * 0.55), width: w * 0.85, height: h * 0.7),
      bushPaint,
    );

    // Second overlapping oval for natural shape
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.35, h * 0.6), width: w * 0.6, height: h * 0.65),
      Paint()..color = const Color(0xFF43A047).withValues(alpha: 0.6),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.65, h * 0.6), width: w * 0.6, height: h * 0.65),
      Paint()..color = const Color(0xFF2E7D32).withValues(alpha: 0.6),
    );

    // Highlight
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.35, h * 0.35), width: w * 0.25, height: h * 0.15),
      Paint()..color = const Color(0xFF81C784).withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────
// OBSTACLE PAINTER — construction barrier
// ─────────────────────────────────────────────────────────
class _ObstaclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h * 0.92), width: w * 0.9, height: h * 0.08),
      shadowPaint,
    );

    // Main body
    final bodyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [
          Color(0xFFE53935),
          Color(0xFFC62828),
          Color(0xFFB71C1C),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.05, h * 0.05, w * 0.9, h * 0.85),
        const Radius.circular(6),
      ),
      bodyPaint,
    );

    // Diagonal stripes (safety barrier look)
    final stripePaint = Paint()..color = Colors.white.withValues(alpha: 0.85);
    for (int i = 0; i < 6; i++) {
      double offset = i * (h * 0.15);
      final stripePath = Path()
        ..moveTo(w * 0.05 + offset * 0.5, h * 0.05 + offset)
        ..lineTo(w * 0.05 + offset * 0.5 + w * 0.3, h * 0.05 + offset)
        ..lineTo(w * 0.05 + w * 0.9, h * 0.05 + offset + w * 0.25)
        ..lineTo(w * 0.05 + w * 0.9 - w * 0.3, h * 0.05 + offset + w * 0.25)
        ..close();
      canvas.drawPath(stripePath, stripePaint);
    }

    // Top bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.02, h * 0.02, w * 0.96, h * 0.12),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFFFA000),
    );

    // Bottom bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.02, h * 0.86, w * 0.96, h * 0.12),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFFFA000),
    );

    // Border
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.05, h * 0.05, w * 0.9, h * 0.85),
        const Radius.circular(6),
      ),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────
// COIN PAINTER
// ─────────────────────────────────────────────────────────
class _CoinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);
    final radius = math.min(w, h) / 2 - 2;

    // Glow
    final glowPaint = Paint()
      ..color = const Color(0xFFFFD600).withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(center, radius + 4, glowPaint);

    // Outer ring
    canvas.drawCircle(
      center, radius,
      Paint()..color = const Color(0xFFFFB300),
    );

    // Inner circle
    canvas.drawCircle(
      center, radius * 0.8,
      Paint()..color = const Color(0xFFFFD600),
    );

    // Shine/highlight
    canvas.drawCircle(
      Offset(center.dx - radius * 0.25, center.dy - radius * 0.25),
      radius * 0.35,
      Paint()..color = const Color(0xFFFDE74C).withValues(alpha: 0.5),
    );

    // Dollar sign
    final textPainter = TextPainter(
      text: TextSpan(
        text: '\$',
        style: TextStyle(
          color: const Color(0xFFE65100),
          fontSize: radius * 1.1,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2, center.dy - textPainter.height / 2),
    );

    // Border
    canvas.drawCircle(
      center, radius,
      Paint()
        ..color = const Color(0xFFE65100).withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────
// MAIN GAME SCREEN
// ─────────────────────────────────────────────────────────
class GameScreen extends StatefulWidget {
  @override
  _GameScreenState createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  Duration _lastTime = Duration.zero;

  double cameraAbsoluteZ = 0.0;
  double speed = 8.0; // Much slower start
  int score = 0;
  int coinsCollected = 0;
  bool isGameOver = false;
  bool isStarted = false;

  int currentLane = 0; // -1 (left), 0 (center), 1 (right)
  double playerX = 0.0;
  double targetLaneX = 0.0;

  List<GameObject> objects = [];
  double lastSpawnZ = 10.0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void startGame() {
    setState(() {
      cameraAbsoluteZ = 0.0;
      speed = 8.0;
      score = 0;
      coinsCollected = 0;
      isGameOver = false;
      isStarted = true;
      currentLane = 0;
      targetLaneX = 0.0;
      playerX = 0.0;
      objects.clear();
      lastSpawnZ = 10.0;
      _lastTime = Duration.zero;
      _ticker.start();
    });
  }

  void _onTick(Duration elapsed) {
    if (_lastTime == Duration.zero) {
      _lastTime = elapsed;
      return;
    }
    double dt = (elapsed - _lastTime).inMilliseconds / 1000.0;
    _lastTime = elapsed;

    if (isGameOver) return;

    // Cap dt to prevent huge jumps
    if (dt > 0.05) dt = 0.05;

    setState(() {
      // Move camera forward
      cameraAbsoluteZ += speed * dt;
      score = (cameraAbsoluteZ / 10).toInt();
      speed += dt * 0.08; // gradual speed increase (slower acceleration)

      // Smooth lane movement with easing (wider lanes for bigger scale)
      double targetX = currentLane * 1.8;
      if ((playerX - targetX).abs() < 0.01) {
        playerX = targetX;
      } else {
        playerX += (targetX - playerX) * 7.0 * dt;
      }

      // Spawn objects
      double maxVisualZ = 80.0;
      while (cameraAbsoluteZ + maxVisualZ > lastSpawnZ) {
        spawnRow(lastSpawnZ);
        lastSpawnZ += 15.0;
      }

      // Collision detection & cleanup
      double playerZ = cameraAbsoluteZ + 1.5;
      double collisionWidth = 1.3;
      List<GameObject> toRemove = [];

      for (var obj in objects) {
        if (obj.absoluteZ < cameraAbsoluteZ - 5.0) {
          toRemove.add(obj);
        } else {
          double zDist = (obj.absoluteZ - playerZ).abs();
          double xDist = (obj.worldX - playerX).abs();

          if (obj.type == ObjectType.obstacle && zDist < 1.5) {
            if (xDist < collisionWidth) {
              isGameOver = true;
              _ticker.stop();
            }
          } else if (obj.type == ObjectType.coin && zDist < 1.5) {
            if (xDist < collisionWidth) {
              coinsCollected++;
              score += 50;
              toRemove.add(obj);
            }
          }
        }
      }
      objects.removeWhere((obj) => toRemove.contains(obj));
    });
  }

  void spawnRow(double z) {
    final rand = math.Random();

    // Scenery on both sides
    if (rand.nextDouble() > 0.1) {
      // Left side scenery — placed wider for bigger road
      objects.add(GameObject(worldX: -5.5, worldY: 0, absoluteZ: z, type: ObjectType.tree));
      // Right side scenery
      objects.add(GameObject(worldX: 5.5, worldY: 0, absoluteZ: z + 2.0, type: ObjectType.tree));

      // Bushes between trees
      if (rand.nextDouble() > 0.4) {
        objects.add(GameObject(worldX: -4.5, worldY: 0, absoluteZ: z + 1.0, type: ObjectType.bush));
        objects.add(GameObject(worldX: 4.5, worldY: 0, absoluteZ: z + 3.0, type: ObjectType.bush));
      }
    }

    // Obstacles on road (wider lane spacing)
    if (rand.nextDouble() > 0.35) {
      int lane = rand.nextInt(3) - 1;
      objects.add(GameObject(worldX: lane * 1.8, worldY: 0, absoluteZ: z + 2.0, type: ObjectType.obstacle));

      // Sometimes add a second obstacle in another lane
      if (rand.nextDouble() > 0.6) {
        int lane2 = (lane == 0) ? (rand.nextBool() ? -1 : 1) : 0;
        objects.add(GameObject(worldX: lane2 * 1.8, worldY: 0, absoluteZ: z + 4.0, type: ObjectType.obstacle));
      }
    }

    // Coins (wider lane spacing)
    if (rand.nextDouble() > 0.4) {
      int coinLane = rand.nextInt(3) - 1;
      int coinCount = rand.nextInt(3) + 1;
      for (int i = 0; i < coinCount; i++) {
        objects.add(GameObject(
          worldX: coinLane * 1.8,
          worldY: 0,
          absoluteZ: z + 5.0 + (i * 2.0),
          type: ObjectType.coin,
        ));
      }
    }
  }

  void onSwipeLeft() {
    if (!isStarted || isGameOver) return;
    if (currentLane > -1) currentLane--;
  }

  void onSwipeRight() {
    if (!isStarted || isGameOver) return;
    if (currentLane < 1) currentLane++;
  }

  // ── Build Object Widgets ──

  Widget buildObject(GameObject obj, SceneProjection proj) {
    double relativeZ = obj.absoluteZ - cameraAbsoluteZ;
    if (relativeZ < 0.1) return const SizedBox.shrink();

    ProjectedPoint p = proj.project(obj.worldX, obj.worldY, relativeZ);

    // Check if object is on screen
    if (p.y < -200 || p.y > proj.screenSize.height + 200) {
      return const SizedBox.shrink();
    }

    Widget content;
    double baseWidth;
    double baseHeight;

    switch (obj.type) {
      case ObjectType.tree:
        baseWidth = 200;
        baseHeight = 320;
        content = SizedBox(
          width: baseWidth,
          height: baseHeight,
          child: CustomPaint(painter: _TreePainter()),
        );
        break;

      case ObjectType.bush:
        baseWidth = 90;
        baseHeight = 65;
        content = SizedBox(
          width: baseWidth,
          height: baseHeight,
          child: CustomPaint(painter: _BushPainter()),
        );
        break;

      case ObjectType.obstacle:
        baseWidth = 130;
        baseHeight = 150;
        content = SizedBox(
          width: baseWidth,
          height: baseHeight,
          child: CustomPaint(painter: _ObstaclePainter()),
        );
        break;

      case ObjectType.coin:
        baseWidth = 65;
        baseHeight = 65;
        content = SizedBox(
          width: baseWidth,
          height: baseHeight,
          child: CustomPaint(painter: _CoinPainter()),
        );
        break;
    }

    double drawScale = p.scale * 3.0;
    if (drawScale < 0.05) return const SizedBox.shrink();

    return Positioned(
      left: p.x - (baseWidth / 2),
      top: p.y - baseHeight,
      width: baseWidth,
      height: baseHeight,
      child: Transform.scale(
        scale: drawScale,
        alignment: Alignment.bottomCenter,
        child: content,
      ),
    );
  }

  Widget buildPlayer(SceneProjection proj) {
    if (!isStarted && !isGameOver) return const SizedBox.shrink();

    double relativeZ = 1.5;
    ProjectedPoint p = proj.project(playerX, 0, relativeZ);

    double baseWidth = 180;
    double baseHeight = 150;

    return Positioned(
      left: p.x - (baseWidth / 2),
      top: p.y - baseHeight,
      width: baseWidth,
      height: baseHeight,
      child: Transform.scale(
        scale: p.scale * 2.0,
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: baseWidth,
          height: baseHeight,
          child: CustomPaint(painter: _CarPainter()),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final paddingTop = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      body: GestureDetector(
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity == null) return;
          if (details.primaryVelocity! < -30) {
            onSwipeLeft();
          } else if (details.primaryVelocity! > 30) {
            onSwipeRight();
          }
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth == 0) return Container();

            SceneProjection proj = SceneProjection(
              Size(constraints.maxWidth, constraints.maxHeight),
            );

            // Z-sort objects far to near
            List<GameObject> sortedObjects = List.from(objects);
            sortedObjects.sort((a, b) => b.absoluteZ.compareTo(a.absoluteZ));

            return Stack(
              children: [
                // ── Road & Environment ──
                CustomPaint(
                  painter: RoadPainter(
                    cameraAbsoluteZ: cameraAbsoluteZ,
                    proj: proj,
                    segmentLength: 2.0,
                    maxZ: 80.0,
                  ),
                  size: Size.infinite,
                ),

                // ── Game Objects ──
                ...sortedObjects.map((obj) => buildObject(obj, proj)),

                // ── Player Car ──
                buildPlayer(proj),

                // ── HUD Overlay ──
                // Score - Top Left
                Positioned(
                  top: paddingTop + 16,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.emoji_events, color: Color(0xFFFFD600), size: 20),
                        const SizedBox(width: 8),
                        Text(
                          "$score",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Coin Count - Top Right
                Positioned(
                  top: paddingTop + 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFFFD600).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFD600),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text(
                              '\$',
                              style: TextStyle(
                                color: Color(0xFFE65100),
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "$coinsCollected",
                          style: const TextStyle(
                            color: Color(0xFFFFD600),
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Speed indicator - Bottom Left
                Positioned(
                  bottom: 32,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "SPEED: ${speed.toInt()}",
                      style: TextStyle(
                        color: speed > 30 ? Colors.red[300] : Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                // Lane indicator - Bottom
                Positioned(
                  bottom: 32,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(3, (i) {
                          int laneIdx = i - 1;
                          bool active = currentLane == laneIdx;
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: active ? 14 : 8,
                            height: active ? 14 : 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: active
                                  ? const Color(0xFFFFCA28)
                                  : Colors.white.withValues(alpha: 0.3),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ),

                // ── Start Screen ──
                if (!isStarted && !isGameOver)
                  Container(
                    color: Colors.black.withValues(alpha: 0.75),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Title
                          Text(
                            "ENDLESS\nRUNNER 3D",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: const Color(0xFFFFCA28),
                              fontSize: 48,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 4,
                              height: 1.1,
                              shadows: const [
                                Shadow(color: Colors.black87, blurRadius: 8, offset: Offset(0, 4)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Swipe Left / Right to Move",
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 16,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 48),
                          ElevatedButton(
                            onPressed: startGame,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFCA28),
                              padding: const EdgeInsets.symmetric(horizontal: 56, vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              elevation: 8,
                              shadowColor: const Color(0xFFFFCA28).withValues(alpha: 0.4),
                            ),
                            child: const Text(
                              "START GAME",
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A1A),
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            "Collect coins. Avoid obstacles.",
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.4),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // ── Game Over Screen ──
                if (isGameOver)
                  Container(
                    color: Colors.black.withValues(alpha: 0.8),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "CRASHED!",
                            style: TextStyle(
                              color: Color(0xFFFF1744),
                              fontSize: 56,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 4,
                              shadows: [
                                Shadow(color: Colors.black87, blurRadius: 12, offset: Offset(0, 4)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: [
                                const Text(
                                  "FINAL SCORE",
                                  style: TextStyle(
                                    color: Colors.white54,
                                    fontSize: 14,
                                    letterSpacing: 3,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "$score",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 48,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 20,
                                      height: 20,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFFFD600),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Center(
                                        child: Text('\$', style: TextStyle(color: Color(0xFFE65100), fontSize: 12, fontWeight: FontWeight.bold)),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "$coinsCollected coins collected",
                                      style: const TextStyle(
                                        color: Color(0xFFFFD600),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 40),
                          ElevatedButton(
                            onPressed: startGame,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFCA28),
                              padding: const EdgeInsets.symmetric(horizontal: 56, vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              elevation: 8,
                              shadowColor: const Color(0xFFFFCA28).withValues(alpha: 0.4),
                            ),
                            child: const Text(
                              "PLAY AGAIN",
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A1A),
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

